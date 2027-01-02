class_name AxeTest
extends PretendPlayer
## Checks the battle axe: where it goes, and what a swing does to the other cart and to your own.
## godot --headless --fixed-fps 60 -- --axe

const KIND := "battle_axe"

var _camera: Camera3D


static func from_command_line(game: Node) -> AxeTest:
	return AxeTest.new(game) if "--axe" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	seed(1)
	await _wait(5)
	RenderingServer.render_loop_enabled = not _shots
	_check_building()
	await _check_swing()
	await _check_own_cart()
	_finish("AXE")


func _on_seat(weapon: String) -> Array[PlannedPart]:
	var plan := StarterCarts.plan("Box")
	CartBase.change(plan, "aluminum_base")
	CrewSeats.fit(plan, 2)
	return SwivelTest.add_turret(plan, "iron_swivel", weapon)


func _check_building() -> void:
	var plan := _on_seat(KIND)
	var axe := PlanTree.find_type(plan, KIND)
	_expect(axe >= 0 and plan[plan[axe].parent].type == "stool", "it goes on the front of the seat")
	_expect(CartCheck.of(plan).overloaded.is_empty(), "and the seat can hold it")
	_expect(FitRules.problem(plan, [plan[axe]]) == "", "with a friend on it: " + FitRules.problem(plan, [plan[axe]]))
	plan = SwivelTest.add_turret(StarterCarts.plan("Box"), "wooden_swivel", KIND)
	_expect(PlanTree.find_type(plan, KIND) < 0, "a wooden swivel can't carry it")


## Two parked carts, side by side, so only the swing can do anything.
func _check_swing() -> void:
	var worn := {}
	for weapon: String in [SwivelTest.POLE, KIND]:
		seed(1)
		var target := _put(StarterCarts.plan("Brick"), Vector3(2.7, 0, -1.6))
		var cart := _put(_on_seat(weapon), Vector3.ZERO)
		_watch(Vector3(-3.0, 3.6, -5.5))
		cart.braking = true
		target.braking = true
		await _wait(20)
		await _shoot("before_" + weapon)
		cart.lean_all(1.0)
		for i in 60:
			await _wait(1)
			if i in [14, 20, 30, 45]:
				await _shoot("%s_%d" % [weapon, i])
		var health := 0.0
		for part in target.parts:
			health += part.health if part.attached else 0.0
		worn[weapon] = target.parts.size() - health
		print("%s: wear %.2f, %d parts left" % [weapon, worn[weapon], target.attached_count()])
		_expect(cart.global_basis.y.y > 0.8 and target.global_basis.y.y > 0.5, "nobody is launched into the sky")
		_clear_road([target, cart])
		await _wait(3)
	_expect(worn[KIND] > worn[SwivelTest.POLE] * 1.3, "an axe does more than a pole: %s" % worn)


func _check_own_cart() -> void:
	var cart := _put(_on_seat(KIND), Vector3.ZERO)
	var before := cart.attached_count()
	for i in 8:
		cart.lean_all(1.0 if i % 2 == 0 else -1.0)
		await _wait(60 if i % 2 == 0 else 25)
	_expect(not cart.has_little_guy() or not cart.has_driver(), "swung too far, it takes our own people off")
	print("our own cart: %d of %d parts left" % [cart.attached_count(), before])
	_clear_road([cart])


## Looks at the middle of the valley from here, for pictures.
func _watch(from: Vector3) -> void:
	if not _shots:
		return
	if not _camera:
		_camera = Camera3D.new()
		_game.add_child(_camera)
	var road := Vector3(0, _ground().height(0, 0), 0)
	_camera.look_at_from_position(road + from, road + Vector3(1, 0.7, -1.2))
	_camera.make_current()


## On the road, `at` metres from the middle of the valley.
func _put(plan: Array[PlannedPart], at: Vector3) -> Cart:
	var cart := Cart.new(plan, "blue" if at.x == 0.0 else "red", Teams.BLUE_TRIM, _game.run.context)
	cart.position = Vector3(at.x, _ground().height(at.x, at.z) + CrashRun.DROP - CartCheck.of(plan).lowest, at.z)
	cart.basis = Basis(Vector3.RIGHT, _ground().slope(at.x, at.z))
	_game.add_child(cart)
	return cart
