class_name SteeringTest
extends Node
## Lets a steady pretend driver try to keep carts in the middle of the road, and checks that
## better parts make that easier. Several of each roll at once, because the pull differs.
## godot --headless --fixed-fps 60 -- --steering

const SECONDS := 6.5
const EACH := 8
## How far ahead the driver looks, in metres.
const AHEAD := 14.0
## From the free start to the best, as [steering wheel, road wheels].
const TIERS := [
	["pot_lid_wheel", "wood_wheel"], ["pot_lid_wheel", "wheel"], ["handlebars", "bicycle_wheel"],
	["steering_wheel", "wheel"], ["race_wheel", "wood_wheel"], ["race_wheel", "wheel"],
]

## Each is {cart, tier, off}, where `off` adds up how far it was from the middle.
var _rides: Array[Dictionary] = []
var _context := BareRun.context()
var _clock := 0.0
var _steps := 0
var _failed := 0


static func from_command_line(_game: Node) -> SteeringTest:
	return SteeringTest.new() if "--steering" in OS.get_cmdline_user_args() else null


func follow(_run: CrashRun) -> void:
	pass


func _ready() -> void:
	seed(3)
	for tier in TIERS.size():
		for i in EACH:
			_rides.append({cart = _roll(TIERS[tier]), tier = tier, off = 0.0, farthest = 0.0})


func _physics_process(delta: float) -> void:
	_clock += delta
	_steps += 1
	for ride in _rides:
		var cart: Cart = ride.cart
		ride.off += absf(cart.position.x)
		ride.farthest = maxf(ride.farthest, absf(cart.position.x))
		# Looks at a spot in the middle of the road ahead, the way AimingPilot looks at a cart.
		var to := cart.to_local(Vector3(0, cart.position.y, cart.position.z - AHEAD))
		cart.steer = clampf(atan2(to.x, -to.z) * 5.0, -1.0, 1.0)
	if _clock > SECONDS:
		set_physics_process(false)
		_judge()


func _judge() -> void:
	var off := []
	for tier in TIERS.size():
		var rides := _rides.filter(func(ride: Dictionary) -> bool: return ride.tier == tier)
		off.append(rides.reduce(func(sum: float, ride: Dictionary) -> float: return sum + ride.off, 0.0) / EACH / _steps)
		var farthest: float = rides.map(func(ride: Dictionary) -> float: return ride.farthest).max()
		print("%-34s %.2f m off on average, %.1f m at worst" % [" on ".join(TIERS[tier]), off[tier], farthest])
	_expect(off[0] > off[-1] * 3.0, "the free parts are much harder to keep straight than the best")
	_expect(off[0] > off[1] and off[4] > off[5], "better road wheels help")
	_expect(off[1] > off[3] and off[3] > off[5], "better steering wheels help")
	_expect(off[0] < 5.0, "even the free parts stay near the road")
	print("STEERING " + ("%d checks failed" % _failed if _failed else "all good"))
	get_tree().quit(mini(_failed, 1))


func _expect(is_true: bool, what: String) -> void:
	print(("ok      " if is_true else "FAILED  ") + what)
	_failed += int(not is_true)


func _roll(parts: Array) -> Cart:
	var plan := StarterCarts.plan("Box")
	for part in plan:
		if part.def().is_steering():
			part.type = parts[0]
		elif part.def().role == PartDef.Role.WHEEL:
			part.type = parts[1]
	var cart := Cart.new(plan, "blue", Teams.BLUE_TRIM, _context)
	cart.collision_layer = 0
	cart.collision_mask = Layers.GROUND
	var z := _context.ground.start_z()
	cart.position = Vector3(0, _context.ground.height(0, z) + CrashRun.DROP - CartCheck.of(plan).lowest, z)
	cart.basis = Basis(Vector3.RIGHT, _context.ground.slope(0, z))
	add_child(cart)
	cart.launch(CrashRun.START_SPEED)
	return cart
