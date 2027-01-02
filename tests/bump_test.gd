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


func _ground() -> Ground:
	return _game.run.context.ground


func _ready() -> void:
	await get_tree().process_frame
	for place in Level.ORDER:
		for kind: String in load("res://places/data/%s.tres" % place).obstacles:
			var def := Course.find(kind)
			if def.moves != ObstacleDef.Moves.TRAPS:
				for aside in ASIDE:
					await _bump(def, aside)
	await _check_rising()
	for look in ["parked_car", "lamp_post"]:
		await _check_solid(look)
	_check_rival_side()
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


## Parked cars and light posts are another matter. You don't go through them, but you don't stay
## stuck against them either.
func _check_solid(look: String) -> void:
	_game.duel.go_to(10)
	_game.begin_run()
	var run: CrashRun = _game.run
	var is_it := func(thing: Smasher) -> bool: return thing.def.model == look and thing.position.z > 63.0
	var thing: Smasher = run.course.roadside[run.course.roadside.find_custom(is_it)]
	for other in run.course.roadside:
		if other != thing:
			# The next one may be right behind.
			other.position.y += 50.0
	await get_tree().physics_frame
	await get_tree().physics_frame
	var cart := _launch(Vector2(thing.position.x, thing.position.z + 8.0))
	var went := cart.linear_velocity.length()
	var steps := 0
	while not thing.is_smashed and steps < 200:
		await get_tree().physics_frame
		steps += 1
	_expect(thing.is_smashed, "a cart smashes a %s" % thing.def.title)
	await get_tree().physics_frame
	_expect(cart.linear_velocity.length() < went * 0.5, "and loses most of its speed")
	_expect(cart.position.z > thing.position.z, "without going through it")
	_expect(cart.condition() < 1.0, "and is worn by it")
	for i in 600:
		await get_tree().physics_frame
	_expect(cart.position.z < thing.position.z - 4.0, "and then goes on: %.1f" % (cart.position.z - thing.position.z))


## Rivals ride on a clear road.
func _check_rival_side() -> void:
	for place in Level.ORDER:
		_game.duel.go_to(Level.ORDER.find(place) * Level.RIVALS_EACH)
		_game.begin_run()
		var run: CrashRun = _game.run
		for thing in run.course.things:
			if thing.position.z < 0.0:
				var aside := absf(thing.position.x - _ground().road_x(thing.position.z))
				_expect(aside > 5.0 or thing is Shopper, "%s is out of the rival's way: %.1f" % [thing.def.title, aside])
				_expect(run.red in thing.get_collision_exceptions(), "and can't touch them")


func _put(def: ObstacleDef, aside: float) -> Obstacle:
	_game.duel.go_to(0)
	_game.begin_run()
	var thing := Obstacle.new(def, _ground())
	_game.run.course._add(thing)
	thing.stand(aside, 68.0, 0.2)
	return thing


func _launch(at := Vector2(0, 76.0)) -> Cart:
	_game.run.start_ride()
	var cart: Cart = _game.run.blue
	cart.position = _ground().on_ground(at.x, at.y) + Vector3.UP * 0.5
	cart.basis = Basis(Vector3.RIGHT, _ground().slope(at.x, at.y))
	cart.launch(SPEED)
	return cart


func _expect(is_right: bool, what: String) -> void:
	if not is_right:
		_failed += 1
		print("FAILED ", what)
