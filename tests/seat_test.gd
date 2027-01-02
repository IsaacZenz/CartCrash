class_name SeatTest
extends PretendBuilder
## Checks what each seat does for whoever sits on it, and changing seats at the stand.
## godot --headless --fixed-fps 60 -- --seats

const LADDER: Array[String] = ["bucket", "stool", "chair", "car_seat"]


static func from_command_line(game: Node) -> SeatTest:
	return SeatTest.new(game) if "--seats" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	_check_ladder()
	_check_jolt()
	_check_rolling_over()
	_check_buying()
	_check_heavy()
	_check_rivals()
	await _check_stand()
	_finish("SEATS")


func _check_ladder() -> void:
	var start := StarterCarts.plan("Box").filter(func(part: PlannedPart) -> bool: return part.def().is_seat)
	_expect(start.size() == 2 and start.all(func(part: PlannedPart) -> bool: return part.type == "bucket"),
		"everyone starts on a metal pail")
	for i in range(1, LADDER.size()):
		var worse := PartLibrary.find(LADDER[i - 1])
		var better := PartLibrary.find(LADDER[i])
		_expect(better.comes_after == LADDER[i - 1] and better.unlock_price > worse.unlock_price, LADDER[i] + " comes next")
		_expect(better.keeps_in > worse.keeps_in and better.strength > worse.strength, "it holds better and is sturdier")
		_expect(better.mass > worse.mass, "and it is heavier")


func _check_jolt() -> void:
	var worn: Array[float] = []
	for type in LADDER:
		var cart := Cart.new(_plan_on(type), "blue", Color.WHITE, _game.run.context)
		var guy: CartPart = cart.parts.filter(func(p: CartPart) -> bool: return p.is_little_guy())[0]
		guy.wear(guy.strength * 1.3)
		worn.append(1.0 - guy.health)
		cart.free()
	_expect(worn[0] > worn[1] and worn[1] > worn[2] and worn[2] > worn[3], "the same jolt does less: %s" % [worn])


func _check_rolling_over() -> void:
	for type: String in ["chair", "car_seat"]:
		var cart := Cart.new(_plan_on(type), "blue", Color.WHITE, _game.run.context)
		_game.add_child(cart)
		cart.freeze = true
		cart.rotation.z = PI
		cart.riders.spill_if_flipped(1.0)
		_expect(cart.has_little_guy() == (type == "car_seat"), "upside down in a %s" % type)
		cart.queue_free()


func _check_buying() -> void:
	var shop := Shop.new()
	shop.pile = {"cash": 15, "wood": 4}
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), shop)
	var plan := blueprint.plan
	var size := plan.size()
	var guy := PlanTree.find_type(plan, "little_guy")
	var driver := PlanTree.find_type(plan, "driver")
	_expect(not _put(blueprint, "stool", guy), "the stool is locked at first")
	_expect(blueprint.apply(["unlock", "stool"]) and shop.pile.cash == 0, "it takes cash to unlock")
	_expect(_put(blueprint, "stool", guy) and shop.pile.wood == 4, "the first one is free")
	_expect(plan.size() == size and _seat_under(plan, "little_guy").type == "stool", "the Little Guy sits on it now")
	_expect(not _put(blueprint, "stool", guy) and shop.pile.wood == 4, "the same seat again is refused")
	_expect(_put(blueprint, "stool", driver) and shop.pile.wood == 0, "the next one costs wood")
	_expect(plan[DriverSeat.find_wheel(plan)].parent == plan.find(_seat_under(plan, "driver")), "the steering wheel stays")
	_expect(_put(blueprint, "bucket", guy) and shop.pile.wood == 2, "the old seat is traded in for half")
	blueprint.apply(["undo"])
	_expect(_seat_under(plan, "little_guy").type == "stool" and shop.pile.wood == 0, "and undo works")
	_expect(PlanTree.is_sound(plan), "the cart is still whole")


## On a nearly full cart, only the difference counts.
func _check_heavy() -> void:
	var rows := StarterCarts.rows("Box")
	while WeightLimit.load_of(PlannedPart.from_rows(rows)) + PartLibrary.find("bucket").mass <= 140.0:
		rows.append(["bucket", Vector3(0, 1.5 + rows.size() * 0.4, 0), 0])
	var blueprint := Blueprint.new(PlannedPart.from_rows(rows))
	var guy := PlanTree.find_type(blueprint.plan, "little_guy")
	_expect(not _put(blueprint, "car_seat", guy), "a car seat is too much for a full cart")
	_expect(_put(blueprint, "stool", guy), "a stool isn't, because the pail comes off")


func _check_rivals() -> void:
	var rng := RandomNumberGenerator.new()
	for beaten: int in [0, 2, 4, 50]:
		var plan: Array[PlannedPart] = RivalCarts.make(rng, 2, beaten).plan
		var types := {}
		for part in plan:
			if part.def().is_seat:
				types[part.type] = true
		var expected := RivalCarts.SEATS[mini(beaten / RivalCarts.RIVALS_PER_SEAT, 2)]
		_expect(types.keys() == [expected] and PlanTree.is_sound(plan), "rivals sit on %s after %d" % [types.keys(), beaten])


func _check_stand() -> void:
	RichShop.fill(_game.duel.shop)
	_game.open_build()
	# With a screen, the parts get their pictures now. The hill would only slow that down.
	get_viewport().disable_3d = true
	await _wait(110 if _shots else 10)
	get_viewport().disable_3d = false
	RenderingServer.render_loop_enabled = false
	var size := _plan().size()
	await _look(Vector3(2.8, 0, -1.6), Vector3(0, 0.4, 0.3))
	await _shoot("pails")
	_shop()._on_part_picked("car_seat")
	for who: String in ["little_guy", "driver"]:
		await _look(Vector3(2.4, 0, 0.4), _plan()[PlanTree.find_type(_plan(), who)].at)
		_expect(_hands().problem == "", "pointing at who sits there works: " + _hands().problem)
		await _shoot("aiming_" + who)
		await _click(MOUSE_BUTTON_LEFT)
		_expect(_seat_under(_plan(), who).type == "car_seat", who + " got a car seat")
	_expect(_plan().size() == size, "and the pails are gone")
	await _click(MOUSE_BUTTON_RIGHT)
	await _look(Vector3(2.4, 0, -2.0), Vector3(0, 0.5, 0.3))
	await _shoot("strapped_in")
	if _shots:
		await _look(Workshop.STAND * 0.75, Workshop.STAND)
		await _key(KEY_E)
		_shop()._panel._tabs.open(_shop()._panel._branches[ShopPanel.FAMILIES.keys().find(PartDef.Family.SEATS)])
		await _shoot("shop")


func _plan_on(type: String) -> Array[PlannedPart]:
	var plan := StarterCarts.plan("Box")
	for i in plan.size():
		if plan[i].def().is_seat:
			SeatSwap.change(plan, i, type)
	return plan


func _put(blueprint: Blueprint, type: String, onto: int) -> bool:
	return blueprint.apply(["add", type, Vector3(0, 1, 0), Vector3.ZERO, blueprint.plan[onto].id])


func _seat_under(plan: Array[PlannedPart], who: String) -> PlannedPart:
	return plan[plan[PlanTree.find_type(plan, who)].parent]
