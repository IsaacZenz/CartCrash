class_name BoosterTest
extends PretendPlayer
## Checks boosters and the control panel: the rules of building, how much they push and who fires
## them. TriggerTest does the rest.
## godot --headless --fixed-fps 60 -- --boosters

const STOOL_AT := Vector3(0.55, 0.29, 0.55)
const REAR := Vector3(0, 0.45, 1.95)
const KINDS: Array[String] = ["fireworks", "extinguisher", "jet_engine", "rocket_engine"]

static func from_command_line(game: Node) -> BoosterTest:
	return BoosterTest.new(game) if "--boosters" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	seed(1)
	await _wait(5)
	_check_panel()
	_check_friend()
	_check_buttons()
	_check_after_crash()
	await _check_pushing()
	_check_who_fires()
	_finish("BOOSTERS")


func _check_panel() -> void:
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), Shop.new())
	var plan := blueprint.plan
	_expect(not _add(blueprint, "control_panel", 0), "the panel doesn't go on the floor")
	_expect(not _add(blueprint, "control_panel", _seat(plan, "little_guy")), "or on the Little Guy's seat")
	_expect(_add(blueprint, "control_panel", _seat(plan, "driver")), "alone, the driver can have it, for free")
	var pail := _add_pail(blueprint)
	_expect(_add(blueprint, "control_panel", pail), "and it can move to another seat")
	var on := plan[pail]
	_expect(_count(plan, "control_panel") == 1 and _seat(plan, "control_panel") == pail, "there is still only one")
	_expect(blueprint.apply(["remove", plan[ControlSeat.find(plan)].id]), "it can come off")
	pail = plan.find(on)
	_expect(_add(blueprint, "control_panel", pail), "and go back on")
	DriverSeat.attach(plan, pail)
	_expect(_seat(plan, "driver") == pail and PlanTree.is_sound(plan), "the steering wheel fits next to it")
	DriverSeat.attach(plan, _seat(plan, "little_guy"))
	_expect(_seat(plan, "control_panel") != _seat(plan, "little_guy"), "the Little Guy never ends up with it")


func _check_friend() -> void:
	for has_pail: bool in [false, true]:
		var blueprint := Blueprint.new(StarterCarts.plan("Box"))
		var plan := blueprint.plan
		_add(blueprint, "control_panel", _add_pail(blueprint) if has_pail else _seat(plan, "driver"))
		CrewSeats.fit(plan, 2)
		_expect(_seat(plan, "passenger") == _seat(plan, "control_panel"), "a friend gets the panel")
		_expect(ControlSeat.problem(plan, _seat(plan, "driver")) != "", "and the driver can't take it")
		DriverSeat.attach(plan, _seat(plan, "passenger"))
		_expect(_seat(plan, "passenger") == _seat(plan, "control_panel"), "also after swapping seats")
		_expect(PlanTree.is_sound(plan), "the cart can be built")
		CrewSeats.fit(plan, 1)
		_expect(ControlSeat.find(plan) >= 0 and PlanTree.is_sound(plan), "it stays when the friend leaves")


func _check_buttons() -> void:
	var blueprint := Blueprint.new(StarterCarts.plan("Box"))
	for i in Triggers.MOST:
		_add(blueprint, "fireworks", 0)
	var warnings := " ".join(CartCheck.of(blueprint.plan).warnings)
	_expect("control panel" in warnings, "you are told that the panel is missing")
	_expect(not _add(blueprint, "fireworks", 0), "there are nine buttons")
	_expect(_add(blueprint, "plank", 0), "other parts still go on")


## What broke off comes back only if it is free.
func _check_after_crash() -> void:
	var cart := _make_cart("fireworks")
	for part in cart.parts:
		if part.def.is_control_panel or part.def.trigger:
			part.detach()
	_expect(cart.triggers.operator() == "" and not cart.triggers.pull(1), "nothing fires without a panel")
	var after := PatchUp.of(cart, RandomNumberGenerator.new()).plan
	_expect(ControlSeat.find(after) >= 0, "a broken panel is replaced for free")
	_expect(_count(after, "fireworks") == 0, "a broken booster is gone")
	cart.free()


## Rolls a cart with each kind down the hill, next to one that never fires.
func _check_pushing() -> void:
	var speeds := {}
	for kind: String in [""] + KINDS:
		var cart := _make_cart(kind if kind else "fireworks")
		cart.collision_layer = 0
		cart.collision_mask = Layers.GROUND
		var z := _ground().start_z()
		cart.position = Vector3(0, _ground().height(0, z) + 0.6, z)
		cart.basis = Basis(Vector3.RIGHT, _ground().slope(0, z))
		add_child(cart)
		cart.launch(CrashRun.START_SPEED)
		speeds[kind] = cart
	await _wait(20)
	for kind: String in KINDS:
		_expect(speeds[kind].triggers.pull(1), kind + " fires")
		_expect(not speeds[kind].triggers.pull(1), "but only once")
	var top := {}
	var lowest := {}
	for i in 160:
		await _wait(1)
		for kind: String in speeds:
			top[kind] = maxf(top.get(kind, 0.0), speeds[kind].linear_velocity.length())
			lowest[kind] = minf(lowest.get(kind, 1.0), speeds[kind].global_basis.y.y)
	print("top speeds: %s, tipped to: %s" % [top, lowest])
	var before := ""
	for kind in KINDS:
		_expect(top[kind] > top[before] + 0.8, "%s is faster than %s" % [kind, before if before else "nothing"])
		_expect(lowest[kind] > 0.6, "and the cart stays on its wheels")
		var state: CartTriggers.State = speeds[kind].triggers.state(speeds[kind].triggers.all()[0])
		_expect(state == CartTriggers.State.USED, "then it is used up")
		before = kind
	for cart: Cart in speeds.values():
		cart.queue_free()


func _check_who_fires() -> void:
	var cart := _make_cart("fireworks", 2)
	_expect(cart.triggers.operator() == "passenger", "a friend at the panel fires")
	for part in cart.parts:
		if part.type == "passenger":
			part.detach()
	_expect(cart.triggers.operator() == "driver", "the driver takes over when they are gone")
	cart.free()


func _make_cart(kind: String, crew := 1) -> Cart:
	var blueprint := Blueprint.new(StarterCarts.plan("Box"))
	CartBase.change(blueprint.plan, "banana_base")
	var plan := add_booster(blueprint.plan, kind)
	CrewSeats.fit(plan, crew)
	return Cart.new(plan, "blue", Color.WHITE, _game.run.context)


## The plan with this booster on the rear, and a panel for the driver.
static func add_booster(from: Array[PlannedPart], kind: String) -> Array[PlannedPart]:
	var blueprint := Blueprint.new(from)
	var plan := blueprint.plan
	var seat := plan[PlanTree.find_type(plan, "driver")].parent
	blueprint.apply(["add", ControlSeat.TYPE, Vector3.ZERO, Vector3.ZERO, plan[seat].id])
	var back := REAR + Vector3(0, 0, PartLibrary.find(kind).size.z / 2.0 - 0.3)
	blueprint.apply(["add", kind, back, Vector3.ZERO, plan[2].id])
	return plan


## Returns its place in the plan.
func _add_pail(blueprint: Blueprint) -> int:
	blueprint.apply(["add", "bucket", STOOL_AT, Vector3.ZERO, blueprint.plan[0].id])
	return blueprint.plan.size() - 1


## The seat that someone, or the panel, is on.
func _seat(plan: Array[PlannedPart], type: String) -> int:
	return plan[PlanTree.find_type(plan, type)].parent


func _count(plan: Array[PlannedPart], type: String) -> int:
	return plan.filter(func(part: PlannedPart) -> bool: return part.type == type).size()


func _add(blueprint: Blueprint, type: String, onto: int) -> bool:
	return blueprint.apply(["add", type, Vector3(0, 1, 0), Vector3.ZERO, blueprint.plan[onto].id])
