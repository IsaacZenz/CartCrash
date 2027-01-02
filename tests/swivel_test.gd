class_name SwivelTest
extends PretendPlayer
## Checks swivel platforms: the rules for what goes on one, turning it, and what a swing does to
## another cart.
## godot --headless --fixed-fps 60 -- --swivel

const PLATFORM_AT := Vector3(0, 0.17, -0.9)
const FRONT_DECK := 1
const POLE := "lance"
## High enough on the stool to swing over the low boards of a box.
const ABOVE_BOARDS := 0.13

var _camera: Camera3D


static func from_command_line(game: Node) -> SwivelTest:
	return SwivelTest.new(game) if "--swivel" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	seed(1)
	await _wait(5)
	RenderingServer.render_loop_enabled = not _shots
	_check_rules()
	_check_seating()
	_check_solo()
	await _check_turning()
	await _check_knocks()
	_finish("SWIVEL")


## A platform in front with a stool for your friend and a pole on the front of the stool.
static func add_turret(from: Array[PlannedPart], platform := "wooden_swivel", weapon := POLE) -> Array[PlannedPart]:
	var blueprint := Blueprint.new(from)
	var plan := blueprint.plan
	blueprint.apply(["add", platform, PLATFORM_AT, Vector3.ZERO, plan[FRONT_DECK].id])
	var base := plan[-1]
	var stool := PartLibrary.find("stool").size
	var top := PLATFORM_AT.y + PartLibrary.find(platform).size.y / 2.0
	blueprint.apply(["add", "stool", Vector3(0, top + stool.y / 2.0, -0.9), Vector3.ZERO, base.id])
	var ahead := (stool.z + PartLibrary.find(weapon).size.z) / 2.0
	blueprint.apply(["add", weapon, plan[-1].at + Vector3(0, ABOVE_BOARDS, -ahead), Vector3.ZERO, plan[-1].id])
	return plan


func _crew_plan(crew: int) -> Array[PlannedPart]:
	var plan := StarterCarts.plan("Box")
	CrewSeats.fit(plan, crew)
	return plan


func _check_rules() -> void:
	var blueprint := Blueprint.new(_crew_plan(1))
	var plan := blueprint.plan
	plan.assign(add_turret(plan))
	blueprint = Blueprint.new(plan)
	plan = blueprint.plan
	var platform := PlanTree.find_type(plan, "wooden_swivel")
	var id := plan[platform].id
	var weight := SwivelPlatform.load_of(plan, platform)
	_expect(weight == 15.0, "a stool and a pole weigh %.1f kg" % weight)
	_expect(not blueprint.apply(["add", "bucket", Vector3(0.4, 0.4, -0.9), Vector3.ZERO, id]), "only one seat fits")
	_expect(not blueprint.apply(["add", "iron_swivel", Vector3(0, 0.4, -0.9), Vector3.ZERO, id]), "no platform on it")
	var before := plan.size()
	_expect(not blueprint.apply(["add", "log_ram", Vector3(0, 0.6, -0.9), Vector3.ZERO, id]), "too heavy is refused")
	_expect(plan.size() == before, "and nothing changed")
	_expect(blueprint.apply(["add", "barrel", Vector3(0.4, 0.6, -0.9), Vector3.ZERO, id]), "a lighter part goes on")
	_expect(not blueprint.apply(["add", "plank", Vector3(0, 0.6, -0.9), Vector3.ZERO, id]), "until it is full")
	_expect(blueprint.apply(["add", "plank", Vector3(0, 0.6, 0.5), Vector3.ZERO, plan[0].id]), "the cart isn't")
	var plank := plan[-1].id
	_expect(not blueprint.apply(["move", plank, Vector3(0, 0.6, -0.9), Vector3.ZERO, id]), "moving one on counts too")
	var stool := plan[PlanTree.find_type(plan, "stool")].id
	_expect(not blueprint.apply(["add", "chair", Vector3.ZERO, Vector3.ZERO, stool]), "and so does a heavier seat")
	_expect(blueprint.apply(["remove", plank]) and blueprint.apply(["undo"]), "undo still works")


func _check_seating() -> void:
	var plan := add_turret(_crew_plan(2))
	var friend := PlanTree.find_type(plan, "passenger")
	_expect(plan[plan[friend].parent].type == "stool", "a friend aboard moves to the seat on the platform")
	plan = add_turret(_crew_plan(1))
	_expect(SwivelPlatform.empty_seat(plan) >= 0, "alone, nobody does")
	CrewSeats.fit(plan, 2)
	friend = PlanTree.find_type(plan, "passenger")
	_expect(plan[plan[friend].parent].type == "stool", "and a friend who joins later sits there")
	_expect(CartCheck.of(plan).overloaded.is_empty(), "the platform can carry it all")
	var words := " ".join(CartCheck.of(plan).warnings)
	_expect("your Little Guy" in words and "low board" not in words, "you see what is in the way: " + words)
	CrewSeats.fit(plan, 1)
	_expect(PlanTree.find_type(plan, POLE) >= 0 and PlanTree.is_sound(plan), "it stays when they leave")
	var bare := Blueprint.new(_crew_plan(1))
	bare.apply(["add", "wooden_swivel", PLATFORM_AT, Vector3.ZERO, bare.plan[FRONT_DECK].id])
	_expect("needs a seat" in " ".join(CartCheck.of(bare.plan).warnings), "without a seat there is a warning")


func _check_solo() -> void:
	var cart := Cart.new(add_turret(_crew_plan(1)), "blue", Color.WHITE, _game.run.context)
	var pole := _part(cart, POLE)
	cart.lean_all(1.0)
	cart.swivel.turn(0.5)
	_expect(not cart.swivel.is_manned_by("passenger") and pole.at == pole.rest_at, "alone it stays still")
	cart.free()


func _check_turning() -> void:
	var plan := add_turret(_crew_plan(2))
	var cart := _put(plan, Vector3(0, 0, _ground().start_z() - 20.0), 0.0)
	var pole := _part(cart, POLE)
	var friend := _part(cart, "passenger")
	var stool := _part(cart, "stool")
	cart.launch(CrashRun.START_SPEED)
	var balance := cart.center_of_mass.x
	cart.lean_all(1.0)
	await _wait(30)
	_expect(pole.at.x > 0.8 and pole.at.z > pole.rest_at.z, "D swings the pole to the right: %s" % pole.at)
	_expect(pole.shape.position == pole.at and pole.visual.position == pole.at, "what it hits turns with it")
	_expect(is_equal_approx(pole.at.distance_to(stool.at), pole.rest_at.distance_to(stool.rest_at)), "still attached")
	_expect(absf(friend.tilt.y) > 0.5, "the friend turns along")
	_expect(cart.center_of_mass.x > balance + 0.02, "and so does the balance")
	cart.lean_all(0.0)
	await _wait(20)
	var angle := pole.tilt.y
	await _wait(10)
	_expect(pole.tilt.y == angle, "letting go holds it there")
	pole.match_wear(0.7, pole.rest_tilt)
	_expect(is_equal_approx(pole.tilt.y, angle), "wear doesn't turn it back")
	var next := PatchUp.of(cart, RandomNumberGenerator.new()).plan
	var patched := next[PlanTree.find_type(next, POLE)]
	_expect(patched.at == pole.rest_at, "the next run starts with it facing front")
	cart.breakage.break_off(cart.parts.find(friend), Vector3.ZERO, 1.0)
	cart.lean_all(-1.0)
	await _wait(10)
	_expect(is_equal_approx(pole.tilt.y, angle), "without your friend it stops")
	# A friend's computer may hear where it stopped only after your friend was thrown out.
	_part(cart, "wooden_swivel").visual.rotation.y += 0.5
	cart.swivel.follow()
	_expect(is_equal_approx(pole.tilt.y, angle + 0.5), "and everything on it ends up where the host says")
	cart.free()


## Two parked carts, side by side, so only the swing can do anything.
func _check_knocks() -> void:
	var worn := {}
	for platform: String in ["", "wooden_swivel", "steel_swivel"]:
		var target := _put(StarterCarts.plan("Soapbox"), Vector3(2.7, 0, -1.6), 0.0)
		var plan := add_turret(_crew_plan(2), platform if platform else "wooden_swivel")
		var cart := _put(plan, Vector3.ZERO, 0.0)
		_watch(Vector3(-3.5, 4.5, 5.5))
		var hits := [0]
		target.crashed.connect(func(_at: Vector3, _speed: float) -> void: hits[0] += 1)
		cart.braking = true
		target.braking = true
		await _wait(20)
		await _shoot("before_" + platform)
		hits[0] = 0
		cart.lean_all(1.0 if platform else 0.0)
		for i in 60:
			await _wait(1)
			if hits[0] == 1:
				await _shoot("knock_" + platform)
				hits[0] += 1
		var health := 0.0
		for part in target.parts:
			health += part.health if part.attached else 0.0
		worn[platform] = target.parts.size() - health
		print("%s: %d knocks, wear %.2f, Little Guy %s, our pole %.2f" % [platform, hits[0], worn[platform],
			"in" if target.has_little_guy() else "out", _part(cart, POLE).health])
		_expect((hits[0] > 0) == (platform != ""), "a swing hits, and a still pole doesn't")
		_expect(cart.global_basis.y.y > 0.8 and target.global_basis.y.y > 0.5, "nobody is launched into the sky")
		_clear_road([target, cart])
		await _wait(2)
	_expect(worn.wooden_swivel > worn[""] + 0.1, "and wears down what it hits: %s" % worn)


func _part(cart: Cart, type: String) -> CartPart:
	return cart.parts[cart.parts.find_custom(func(part: CartPart) -> bool: return part.type == type)]


## Looks at the middle of the valley from here, for pictures.
func _watch(from: Vector3) -> void:
	if not _shots:
		return
	if not _camera:
		_camera = Camera3D.new()
		_game.add_child(_camera)
	var road := Vector3(0, _ground().height(0, 0), 0)
	_camera.look_at_from_position(road + from, road + Vector3(1, 0.7, -1.5))
	_camera.make_current()


## On the road, `at` metres from the middle of the valley.
func _put(plan: Array[PlannedPart], at: Vector3, facing: float) -> Cart:
	var cart := Cart.new(plan, "blue" if at.x == 0.0 else "red", Teams.BLUE_TRIM, _game.run.context)
	cart.position = Vector3(at.x, _ground().height(at.x, at.z) + CrashRun.DROP - CartCheck.of(plan).lowest, at.z)
	cart.basis = Basis(Vector3.RIGHT, _ground().slope(at.x, at.z)) * Basis(Vector3.UP, facing)
	_game.add_child(cart)
	return cart
