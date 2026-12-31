class_name RideTest
extends Node
## Rolls odd carts down the hill, all at once, and checks that sensible things happen.
## godot --headless --fixed-fps 60 -- --rides

const SECONDS := 5.0
const SPACING := 7.0

var _carts := {}
var _top_speed := {}
var _lowest_up := {}
var _clock := 0.0
var _failed := 0


static func from_command_line(_game: Node) -> RideTest:
	return RideTest.new() if "--rides" in OS.get_cmdline_user_args() else null


func follow(_run: CrashRun) -> void:
	pass


func _ready() -> void:
	seed(1)
	_add("plain", [])
	_add("six wheels", [_wheel(-0.95, 0.0), _wheel(0.95, 0.0)])
	var many := []
	for i in 10:
		many.append_array([_wheel(-0.95, -1.4 + i * 0.3), _wheel(0.95, -1.4 + i * 0.3)])
	_add("24 wheels", many)
	_add("front-heavy", [["pole", Vector3(0, 0, -2.9), 1]] + _weights(-3.4))
	_add("held up in front", [["pole", Vector3(0, 0, -2.9), 1], _wheel(0.0, -3.6, "wheel", 11)] + _weights(-3.4))
	_add("sideways wheels", [_wheel(-0.95, 0.0, "wheel", 0, PI / 2.0), _wheel(0.95, 0.0, "wheel", 0, PI / 2.0)])
	_add("on its roof", [], PI)
	_add("roof with wheels", _roof_wheels(), PI)
	_add("tractor tires", [_wheel(-1.05, -0.9, "tractor_tire", 1), _wheel(1.05, -0.9, "tractor_tire", 1),
		_wheel(-1.05, 0.9, "tractor_tire", 2), _wheel(1.05, 0.9, "tractor_tire", 2)])


func _physics_process(delta: float) -> void:
	_clock += delta
	for title: String in _carts:
		var cart: Cart = _carts[title]
		_top_speed[title] = maxf(_top_speed[title], cart.linear_velocity.length())
		_lowest_up[title] = minf(_lowest_up[title], cart.global_basis.y.y)
	if _clock > SECONDS:
		set_physics_process(false)
		_judge()


func _judge() -> void:
	for title: String in _carts:
		var speed: float = _top_speed[title]
		print("%-18s top %.1f m/s, tipped to %.2f" % [title, speed, _lowest_up[title]])
	for title in ["plain", "six wheels", "24 wheels", "held up in front", "tractor tires"]:
		_expect(_top_speed[title] > 10.0 and _top_speed[title] < 25.0 and _lowest_up[title] > 0.6, title + " rolls well")
	_expect(_top_speed["front-heavy"] < _top_speed["held up in front"] - 2.0, "a front-heavy cart digs in")
	_expect(_top_speed["sideways wheels"] < _top_speed["plain"] - 3.0, "sideways wheels drag")
	_expect(_top_speed["roof with wheels"] > _top_speed["on its roof"] + 3.0, "wheels on the roof roll upside down")
	print("RIDES " + ("%d checks failed" % _failed if _failed else "all good"))
	get_tree().quit(mini(_failed, 1))


func _expect(is_true: bool, what: String) -> void:
	print(("ok      " if is_true else "FAILED  ") + what)
	_failed += int(not is_true)


func _add(title: String, extras: Array, roll := 0.0) -> void:
	var plan := PlannedPart.from_rows(StarterCarts.BASE + extras)
	var cart := Cart.new(plan, "blue", CrashRun.PLAYER_TRIM)
	# Out of each other's way, but all on the same road.
	cart.collision_layer = 0
	cart.collision_mask = Layers.GROUND
	var z := CrashRun.START_Z
	var lift := 1.5 if roll else CrashRun.DROP - CartCheck.of(plan).lowest
	cart.position = Vector3(0, Hill.height(0, z) + lift, z)
	cart.basis = Basis(Vector3.RIGHT, Hill.slope(0, z)) * Basis(Vector3.BACK, roll)
	add_child(cart)
	cart.launch(CrashRun.START_SPEED)
	_carts[title] = cart
	_top_speed[title] = 0.0
	_lowest_up[title] = 1.0


func _wheel(x: float, z: float, type := "wheel", onto := 0, turn := 0.0) -> Array:
	return [type, Vector3(x, -0.12, z), onto, Vector3(0, turn, 0)]


## Six counterweights in two layers.
func _weights(z: float) -> Array:
	var rows := []
	for y in [0.32, 0.83]:
		for i in 3:
			rows.append(["counterweight", Vector3(0, y, z + i * 0.5), 11])
	return rows


func _roof_wheels() -> Array:
	var rows := []
	for x in [-0.7, 0.7]:
		for z in [-1.3, 1.3]:
			var number := 11 + rows.size()
			rows.append(["beam", Vector3(x, 0.7, z), 1 if z < 0.0 else 2, Vector3(PI / 2.0, 0, 0)])
			rows.append(["wheel", Vector3(x, 1.45, z), number, Vector3.ZERO])
	return rows
