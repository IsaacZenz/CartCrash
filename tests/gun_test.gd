class_name GunTest
extends PretendPlayer
## Checks the big weapons: where they go, who fires them, and what they do to both carts.
## godot --headless --fixed-fps 60 -- --guns

const DECK := 1
const PLATFORM_AT := Vector3(0, 0.17, -0.9)
## Where each goes, which platform it needs, and which base can carry that.
const SETUPS := {
	"harpoon_gun": [Vector3(0, 0.5, -1.55), "iron_swivel", "aluminum_base"],
	"pirate_cannon": [Vector3(0.0, 0.5, -1.8), "steel_swivel", "junker_base"],
	"ball_crane": [Vector3(0, 1.18, -1.35), "steel_swivel", "junker_base"],
}

var _camera: Camera3D


static func from_command_line(game: Node) -> GunTest:
	return GunTest.new(game) if "--guns" in OS.get_cmdline_user_args() else null


## The Box cart with a friend who can aim and fire this. `crew` 1 is without the friend.
static func armed(weapon: String, crew := 2) -> Array[PlannedPart]:
	var start := StarterCarts.plan("Box")
	if weapon == "tank_turret":
		CartBase.change(start, "tank_base")
		start.remove_at(PlanTree.find_type(start, "low_board"))
	else:
		CartBase.change(start, SETUPS[weapon][2])
	var blueprint := Blueprint.new(start)
	var plan := blueprint.plan
	if weapon == "tank_turret":
		blueprint.apply(["add", weapon, Vector3(0, 0.39, -0.95), Vector3.ZERO, plan[DECK].id])
	else:
		blueprint.apply(["add", SETUPS[weapon][1], PLATFORM_AT, Vector3.ZERO, plan[DECK].id])
		var platform := plan[-1].id
		blueprint.apply(["add", "stool", Vector3(0, 0.41, -0.9), Vector3.ZERO, platform])
		blueprint.apply(["add", weapon, SETUPS[weapon][0], Vector3.ZERO, platform])
	CrewSeats.fit(plan, crew)
	return plan


func _ready() -> void:
	seed(1)
	await _wait(5)
	RenderingServer.render_loop_enabled = not _shots
	_check_rules()
	_check_who_fires()
	await _check_shots()
	await _check_own_wall()
	await _check_rope()
	await _check_ball()
	_finish("GUNS")


func _check_rules() -> void:
	var blueprint := Blueprint.new(StarterCarts.plan("Box"))
	var plan := blueprint.plan
	for weapon: String in SETUPS:
		var add := ["add", weapon, Vector3(0, 0.6, -1.0), Vector3.ZERO, plan[DECK].id]
		_expect(not blueprint.apply(add), weapon + " doesn't go on the floor")
		_expect(PlanTree.find_type(armed(weapon), weapon) >= 0, "but it goes on its platform")
	plan = armed("tank_turret")
	var turret := PlanTree.find_type(plan, "tank_turret")
	_expect(turret >= 0 and CartCheck.of(plan).overloaded.is_empty(), "a tank hull carries the turret")
	_expect(plan[PlanTree.find_type(plan, "passenger")].parent == turret, "and a friend sits down in it")
	_expect(not SeatSwap.is_swap(plan, "chair", turret), "a chair doesn't take its place")
	blueprint = Blueprint.new(plan)
	_expect(not blueprint.apply(["add", "stool", Vector3(0, 0.8, -0.9), Vector3.ZERO, blueprint.plan[turret].id]),
		"and doesn't fit on it")
	for base: String in ["banana_base", "junker_base"]:
		var other := StarterCarts.plan("Box")
		CartBase.change(other, base)
		_expect(WeightLimit.problem(other, "tank_turret", DECK) != "", base + " can't carry it")


func _check_who_fires() -> void:
	var cart := Cart.new(armed("pirate_cannon"), "blue", Color.WHITE)
	_expect(cart.triggers.who_fires(cart.triggers.all()[0]) == "passenger", "whoever turns the platform fires")
	_expect(cart.triggers.loaded_gun("passenger") == 1 and cart.triggers.loaded_gun("driver") == 0, "and no one else")
	_expect(not Triggers.needs_panel(armed("pirate_cannon")), "without a control panel")
	cart.free()
	var plan := armed("pirate_cannon", 1)
	_expect(Triggers.needs_panel(plan), "alone you need one")
	var blueprint := Blueprint.new(plan)
	var seat := blueprint.plan[PlanTree.find_type(blueprint.plan, "driver")].parent
	blueprint.apply(["add", ControlSeat.TYPE, Vector3.ZERO, Vector3.ZERO, blueprint.plan[seat].id])
	cart = Cart.new(blueprint.plan, "blue", Color.WHITE)
	_expect(cart.triggers.who_fires(cart.triggers.all()[0]) == "driver", "and then it's the driver")
	cart.free()


## One shot each at a cart that stands still, 14 metres ahead.
func _check_shots() -> void:
	var lost := {}
	for weapon: String in ["harpoon_gun", "pirate_cannon", "tank_turret"]:
		var target := _put(StarterCarts.plan("Brick"), Vector3(0, 0, -7), PI)
		var cart := _put(armed(weapon), Vector3(0, 0, 7), 0.0)
		var guns := _guns(cart, target)
		await _wait(20)
		_watch(Vector3(2.6, 2.0, 2.6), Vector3(0, 0.8, 5.6))
		await _shoot(weapon + "_ready")
		_watch(Vector3(8, 3.5, 6))
		var kick := [0.0]
		_expect(cart.triggers.pull(1) and not cart.triggers.pull(1), weapon + " fires once")
		for i in 50:
			await _wait(1)
			kick[0] = maxf(kick[0], cart.linear_velocity.z)
			if i in [2, 9, 16, 45]:
				await _shoot("%s_%d" % [weapon, i])
		lost[weapon] = target.parts.size() - target.attached_count()
		print("%s: %d parts off, kicks %.1f m/s, tips to %.2f, Little Guy %s" % [weapon, lost[weapon], kick[0],
			cart.global_basis.y.y, "in" if target.has_little_guy() else "out"])
		_expect(cart.global_basis.y.y > 0.7, "and the cart that fires stays upright")
		guns.free()
		_clear_road([target, cart])
		await _wait(3)
	_expect(lost.pirate_cannon > 0, "a cannonball knocks parts off")
	_expect(lost.tank_turret > lost.pirate_cannon, "and a tank shell more")


## Nothing is spared, so a wall in front of your own cannon is in the way.
func _check_own_wall() -> void:
	var plan := armed("pirate_cannon")
	plan.append_array(PlannedPart.from_rows([["plank_wall", Vector3(0, 0.75, -3.0), DECK]]))
	var target := _put(StarterCarts.plan("Brick"), Vector3(0, 0, -9), PI)
	var cart := _put(plan, Vector3.ZERO, 0.0)
	var guns := _guns(cart, target)
	await _wait(5)
	cart.triggers.pull(1)
	await _wait(5)
	_expect(not cart.parts[-1].attached, "you can shoot your own wall")
	guns.free()
	_clear_road([target, cart])
	await _wait(3)


## The other cart drives away with a harpoon in it.
func _check_rope() -> void:
	for kind: String in ["Box", "Brick"]:
		var target := _put(StarterCarts.plan(kind), Vector3(0, 0, -6), PI)
		var cart := _put(armed("harpoon_gun"), Vector3(0, 0, 4), 0.0)
		var guns := _guns(cart, target)
		await _wait(10)
		_watch(Vector3(8, 3.5, 2))
		cart.triggers.pull(1)
		await _wait(20)
		var rope: RopePull = (guns.get_children().filter(func(n: Node) -> bool: return n is Shell)[0] as Shell)._rope
		_expect(rope.holds() != null, kind + ": the harpoon sticks")
		target.linear_velocity = Vector3(0, 0, -14)
		target.damage.expect(target.linear_velocity)
		var fastest := 0.0
		for i in 90:
			await _wait(1)
			fastest = maxf(fastest, -cart.linear_velocity.z)
			if i in [10, 30, 60]:
				await _shoot("rope_%s_%d" % [kind, i])
		print("%s: we get dragged at %.1f m/s, they still go %.1f, it holds %s, %d parts off" % [kind, fastest,
			target.linear_velocity.length(), rope.holds(), target.parts.size() - target.attached_count()])
		_expect(fastest > 2.0 or target.attached_count() < target.parts.size(), "either it pulls us along or something comes off")
		_expect(target.linear_velocity.length() < 13.0, "and it slows them down")
		_expect(cart.global_position.is_finite() and cart.linear_velocity.length() < 25.0, "without going wild")
		guns.free()
		_clear_road([target, cart])
		await _wait(3)


## Two carts side by side, and a friend who swings the crane round.
func _check_ball() -> void:
	var target := _put(StarterCarts.plan("Soapbox"), Vector3(2.9, 0, -1.2), 0.0)
	var cart := _put(armed("ball_crane"), Vector3.ZERO, 0.0)
	var guns := _guns(cart, target)
	target.braking = true
	cart.braking = true
	var hits := [0, 0]
	target.crashed.connect(func(_at: Vector3, _speed: float) -> void: hits[0] += 1)
	cart.bumped.connect(func(_at: Vector3, _speed: float) -> void: hits[1] += 1)
	await _wait(40)
	_watch(Vector3(-4.0, 1.8, -4.0), Vector3(0, 1.2, -1.2))
	await _shoot("crane_ready")
	_watch(Vector3(-3.5, 4.0, -7.5))
	_expect(hits == [0, 0] and guns.balls[0].velocity.length() < 1.0, "a hanging ball does nothing: %s" % [hits])
	var farthest := 0.0
	for i in 240:
		cart.lean_all(1.0 if i % 120 < 60 else -1.0)
		await _wait(1)
		farthest = maxf(farthest, guns.balls[0].global_position.distance_to(cart.global_position))
		if i in [15, 30, 90]:
			await _shoot("crane_%d" % i)
	print("crane: hit them %d times and us %d times, %d of their parts off" % [hits[0], hits[1],
		target.parts.size() - target.attached_count()])
	_expect(hits[0] > 0, "swinging it hits them")
	_expect(farthest < 6.0, "and the ball stays on its chain: %.1f m" % farthest)
	for i in 400:
		cart.lean_all(1.0)
		await _wait(1)
	_expect(hits[1] > 0, "all the way around it hits us")
	_expect(cart.global_basis.y.y > 0.6, "nobody is launched into the sky")
	guns.free()
	_clear_road([target, cart])


func _guns(cart: Cart, target: Cart) -> Guns:
	var guns := Guns.new([cart, target])
	_game.add_child(guns)
	return guns


## Looks at the middle of the valley from here, for pictures.
func _watch(from: Vector3, to := Vector3(0, 0.7, -0.5)) -> void:
	if not _shots:
		return
	if not _camera:
		_camera = Camera3D.new()
		_game.add_child(_camera)
	var road := Vector3(0, Hill.height(0, 0), 0)
	_camera.look_at_from_position(road + from, road + to)
	_camera.make_current()


## On the road, `at` metres from the middle of the valley.
func _put(plan: Array[PlannedPart], at: Vector3, facing: float) -> Cart:
	var cart := Cart.new(plan, "blue" if facing == 0.0 and at.x == 0.0 else "red", CrashRun.PLAYER_TRIM)
	cart.position = Vector3(at.x, Hill.height(at.x, at.z) + CrashRun.DROP - CartCheck.of(plan).lowest, at.z)
	cart.basis = Basis(Vector3.RIGHT, Hill.slope(at.x, at.z)) * Basis(Vector3.UP, facing)
	_game.add_child(cart)
	return cart
