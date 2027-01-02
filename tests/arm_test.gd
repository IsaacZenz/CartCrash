class_name ArmTest
extends PretendPlayer
## Checks the wooden arm: what sets it off, and what it does to both carts.
## godot --headless --fixed-fps 60 -- --arms

const KIND := "wooden_arm"
## About how fast carts meet, in m/s.
const SPEED := 14.0

var _camera: Camera3D


static func from_command_line(game: Node) -> ArmTest:
	return ArmTest.new(game) if "--arms" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	seed(1)
	await _wait(5)
	RenderingServer.render_loop_enabled = not _shots
	_check_warning()
	await _check_touch()
	await _check_crash()
	await _check_blow()
	await _check_roof()
	await _check_own_cart()
	await _check_thrown()
	_finish("ARMS")


func _plan() -> Array[PlannedPart]:
	return GadgetTest.add_front(StarterCarts.plan("Box"), KIND)


## With a high wall in front, so the fist comes down on it.
func _with_wall() -> Array[PlannedPart]:
	var plan := _plan()
	plan.append_array(PlannedPart.from_rows([["plank_wall", Vector3(0, 1.1, -2.6), 1]]))
	return plan


func _check_warning() -> void:
	_expect(Triggers.count(_plan()) == 0 and not Triggers.needs_panel(_plan()), "it needs no key and no panel")
	_expect("wooden arm" not in " ".join(CartCheck.of(_plan()).warnings), "the way down is free in front")
	var words := " ".join(CartCheck.of(_with_wall()).warnings)
	_expect("wooden arm hits the wood panel" in words, "the workshop says what it will hit: " + words)
	var plan := StarterCarts.plan("Box")
	plan.append_array(PlannedPart.from_rows([[KIND, Vector3(0, 0.51, 1.5), 2]]))
	words = " ".join(CartCheck.of(plan).warnings)
	_expect("the driver" in words, "people too: " + words)


func _check_touch() -> void:
	var cart := _put(_plan(), Vector3.ZERO, 0.0)
	cart.crashed.emit(Vector3.ZERO, CartArms.TOUCH - 0.1)
	cart.bumped.emit(Vector3.ZERO, 9.0)
	await _wait(20)
	_expect(not cart.arms.is_used(_arm(cart)), "a soft touch or a bump of its own doesn't set it off")
	_clear_road([cart])
	await _wait(2)


## Two carts that meet head on set it off, but not before.
func _check_crash() -> void:
	var target := _put(StarterCarts.plan("Soapbox"), Vector3(0, 0, -5.0), PI)
	var cart := _put(_plan(), Vector3(0, 0, 5.0), 0.0)
	_watch(Vector3(7, 2.6, 1.0))
	cart.launch(SPEED)
	target.launch(SPEED)
	await _wait(6)
	_expect(cart.arms.angle_of(_arm(cart)) == ArmPath.RAISED, "it stands up until the crash")
	await _shoot("before")
	for i in 48:
		await _wait(1)
		if i % 6 == 0:
			await _shoot("crash_%02d" % i)
	_expect(cart.arms.is_used(_arm(cart)), "the crash sets it off")
	_expect(cart.arms.angle_of(_arm(cart)) > PI / 4.0, "and it comes down")
	_clear_road([target, cart])
	await _wait(3)


## Nose to nose with a rival who stands still, so only the arm can do anything: once for real, and once
## on a computer that only watches.
func _check_blow() -> void:
	for decides: bool in [true, false]:
		var plan := StarterCarts.plan("Brick")
		plan[PlanTree.find_type(plan, "little_guy")].hold = RivalCarts.LITTLE_GUY_HOLD
		var target := _put(plan, Vector3(0, 0, -3.5), PI)
		var cart := _put(_plan(), Vector3.ZERO, 0.0)
		cart.arms.decides = decides
		await _wait(20)
		var before := target.attached_count()
		cart.crashed.emit(Vector3.ZERO, 8.0)
		await _wait(40)
		var left := target.attached_count()
		print("%d of %d of theirs left, angle %.2f" % [left, before, cart.arms.angle_of(_arm(cart))])
		_expect((left < before) == decides, "it breaks something" if decides else "but only where that is decided")
		_expect(target.has_little_guy() != decides, "and shakes their Little Guy off" if decides else "nobody falls")
		left = target.attached_count()
		cart.crashed.emit(Vector3.ZERO, 8.0)
		await _wait(40)
		_expect(target.attached_count() == left, "a second crash does nothing")
		_clear_road([target, cart])
		await _wait(3)


## Whoever has a roof over their head stays on, unlike in the last check.
func _check_roof() -> void:
	var level := Level.new(4)
	var plan: Array[PlannedPart] = LevelCarts.make(_game.duel.rng, 1, level, CartBook.BOSS).plan
	_expect(CartCover.has_roof(plan) and not CartCover.has_roof(StarterCarts.plan("Brick")), "only the boss has a roof")
	plan[PlanTree.find_type(plan, "little_guy")].hold = RivalCarts.LITTLE_GUY_HOLD
	var target := _put(plan, Vector3(0, 0, -3.5), PI)
	var cart := _put(_plan(), Vector3.ZERO, 0.0)
	await _wait(20)
	cart.crashed.emit(Vector3.ZERO, 8.0)
	await _wait(40)
	_expect(target.has_little_guy(), "a roof keeps their Little Guy on")
	_clear_road([target, cart])
	await _wait(3)


## It comes down on whatever is there, also when that is ours.
func _check_own_cart() -> void:
	var cart := _put(_with_wall(), Vector3.ZERO, 0.0)
	var wall := cart.parts[-1]
	_watch(Vector3(5, 2.2, 0.5))
	cart.crashed.emit(Vector3.ZERO, 8.0)
	await _wait(40)
	await _shoot("own_wall")
	_expect(wall.health < 0.9 or not wall.attached, "it hits our own wall: %.2f" % wall.health)
	_clear_road([cart])
	await _wait(2)


## Someone who was thrown off gets swept along.
func _check_thrown() -> void:
	var cart := _put(_plan(), Vector3.ZERO, 0.0)
	var ragdoll := Ragdoll.new(PartLibrary.find("driver"), "blue", false, _game.run.context.crew)
	_game.add_child(ragdoll)
	ragdoll.throw(cart.global_transform.translated_local(Vector3(0, 3.5, -3.6)), Vector3.ZERO)
	# A thrown person can't be hit in the first moment.
	await _wait(18)
	cart.crashed.emit(Vector3.ZERO, 8.0)
	var fastest := 0.0
	for i in 30:
		await _wait(1)
		for piece: RigidBody3D in ragdoll.pieces.values():
			fastest = maxf(fastest, piece.linear_velocity.length())
	_expect(fastest > 8.0, "it hits our own people too: %.1f m/s" % fastest)
	_clear_road([cart])


func _arm(cart: Cart) -> CartPart:
	return cart.parts[cart.parts.find_custom(func(part: CartPart) -> bool: return part.type == KIND)]


## Looks at the middle of the valley from here, for pictures.
func _watch(from: Vector3) -> void:
	if not _shots:
		return
	if not _camera:
		_camera = Camera3D.new()
		_game.add_child(_camera)
	var road := Vector3(0, _ground().height(0, 0), 0)
	_camera.look_at_from_position(road + from, road + Vector3(0, 1.1, -0.3))
	_camera.make_current()


## On the road, `at` metres from the middle of the valley.
func _put(plan: Array[PlannedPart], at: Vector3, facing: float) -> Cart:
	var cart := Cart.new(plan, "blue" if facing == 0.0 else "red", Teams.BLUE_TRIM, _game.run.context)
	cart.position = Vector3(at.x, _ground().height(at.x, at.z) + CrashRun.DROP - CartCheck.of(plan).lowest, at.z)
	cart.basis = Basis(Vector3.RIGHT, _ground().slope(at.x, at.z)) * Basis(Vector3.UP, facing)
	_game.add_child(cart)
	return cart
