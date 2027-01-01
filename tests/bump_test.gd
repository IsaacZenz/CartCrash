class_name BumpTest
extends Node
## Drives a cart into every obstacle, in the middle and with one wheel. Each has to knock it off
## its course, and none may stop it.
## godot --headless --fixed-fps 60 -- --bumps

const SPEED := 15.0
const ASIDE: Array[float] = [0.0, 0.35, 0.8]
## Steps, at 120 a second.
const LONG := 180
## The least share of its speed a cart keeps after something light, and after something heavy.
const LIGHT := 20.0
const KEEPS_LIGHT := 0.88
const KEEPS_HEAVY := 0.6

var _game: Node
var _failed := 0


static func from_command_line(game: Node) -> BumpTest:
	return BumpTest.new(game) if "--bumps" in OS.get_cmdline_user_args() else null


func _init(game: Node) -> void:
	_game = game


func follow(_run: CrashRun) -> void:
	pass


func _ready() -> void:
	await get_tree().process_frame
	for place in Level.ORDER:
		for kind: String in load("res://places/data/%s.tres" % place).obstacles:
			var def := Course.find(kind)
			if def.moves != ObstacleDef.Moves.TRAPS:
				for aside in ASIDE:
					await _bump(def, aside)
	await _check_rising()
	print("BUMPS " + ("%d checks failed" % _failed if _failed else "all good"))
	get_tree().quit(mini(_failed, 1))


## On the first hill, which has nothing else on it.
func _bump(def: ObstacleDef, aside: float) -> void:
	var thing := _put(def, aside)
	var cart := _launch()
	var slowest := INF
	var most_aside := 0.0
	for i in LONG:
		await get_tree().physics_frame
		slowest = minf(slowest, cart.linear_velocity.length())
		most_aside = maxf(most_aside, absf(cart.linear_velocity.x))
	var least := SPEED * (KEEPS_LIGHT if def.mass < LIGHT else KEEPS_HEAVY)
	_expect(thing._since_hit < INF, "the cart hits a %s" % def.title)
	_expect(slowest > least, "a %s leaves it at %.1f m/s, at least %.1f" % [def.title, slowest, least])
	_expect(most_aside > 0.4, "and knocks it aside: %.2f m/s" % most_aside)


## A cow that is just getting up doesn't move for anyone, unless it has to.
func _check_rising() -> void:
	var cow := _put(Course.find("cow"), 0.0)
	cow._is_rising = true
	cow.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	var cart := _launch()
	await get_tree().create_timer(1.0).timeout
	_expect(cart.linear_velocity.length() > SPEED * KEEPS_HEAVY, "a cow getting up isn't a wall")


func _put(def: ObstacleDef, aside: float) -> Obstacle:
	_game.duel.go_to(0)
	_game.begin_run()
	var thing := Obstacle.new(def)
	_game.run.course._add(thing)
	thing.stand(aside, 68.0, 0.2)
	return thing


func _launch() -> Cart:
	_game.run.start_ride()
	var cart: Cart = _game.run.player
	cart.position = Hill.on_ground(0, 76.0) + Vector3.UP * 0.5
	cart.basis = Basis(Vector3.RIGHT, Hill.slope(0, 76.0))
	cart.launch(SPEED)
	return cart


func _expect(is_right: bool, what: String) -> void:
	if not is_right:
		_failed += 1
		print("FAILED ", what)
