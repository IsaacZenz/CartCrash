class_name ShopTest
extends Node
## Checks the sums behind the stand: prices, special buys, spares, undo and saving.
## godot --headless --fixed-fps 60 -- --shop

var _failed := 0


static func from_command_line(_game: Node) -> ShopTest:
	return ShopTest.new() if "--shop" in OS.get_cmdline_user_args() else null


func follow(_run: CrashRun) -> void:
	pass


func _ready() -> void:
	_check_prices()
	_check_building()
	_check_steering()
	_check_old_cart()
	_check_saving()
	_check_too_late()
	_check_every_part()
	print("SHOP " + ("%d checks failed" % _failed if _failed else "all good"))
	get_tree().quit(mini(_failed, 1))


func _check_prices() -> void:
	var shop := Shop.new()
	RichShop.fill(shop)
	shop.pile = {"wood": 0, "metal": 20}
	_expect(shop.price("spike") == {"metal": 5}, "a new part has its full price")
	_expect(shop.can_take("spike") and not shop.can_take("beam"), "you need the right material")
	_expect(shop.can_take("wood_wheel"), "a wooden wheel is free")
	shop.take("spike")
	_expect(shop.pile.metal == 15 and shop.price("spike") == {"metal": 5}, "the next one costs the same")
	shop.specials = ["fridge"]
	_expect(shop.price("fridge") == {"metal": 6, "electrical": 2}, "a special buy is half price")
	_expect(shop.sale_value("fridge") == {"metal": 6, "electrical": 2}, "and selling it again earns nothing")
	shop.earn({}, "saw_blade")
	_expect(shop.can_take("saw_blade") and shop.price("saw_blade").is_empty(), "a perfect part is free")
	shop.take("saw_blade")
	_expect(not shop.can_take("saw_blade"), "but only once")
	shop.restock(RandomNumberGenerator.new())
	_expect(shop.specials.size() == SpecialBuys.COUNT, "special buys are restocked")


func _check_building() -> void:
	var shop := Shop.new()
	RichShop.fill(shop)
	shop.pile = {"wood": 9}
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), shop)
	var deck := blueprint.plan[0].id
	var plank := ["add", "beam", Vector3(0, 1, 0), Vector3.ZERO, deck]
	_expect(blueprint.apply(plank) and shop.pile.wood == 3, "sticking a part on pays for it")
	blueprint.apply(["undo"])
	_expect(shop.pile.wood == 9, "undo gives everything back")
	blueprint.apply(plank)
	blueprint.apply(["remove", blueprint.plan[-1].id])
	_expect(shop.pile.wood == 3, "throwing it away gives nothing")
	shop.pile.wood = 1
	_expect(not blueprint.apply(plank), "no credit")


func _check_steering() -> void:
	var shop := Shop.new()
	RichShop.fill(shop)
	shop.pile = {"metal": 30, "electrical": 20}
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), shop)
	var plan := blueprint.plan
	var guy := plan[PlanTree.find_type(plan, "little_guy")]
	var driver := plan[PlanTree.find_type(plan, "driver")]
	var stool := plan[driver.parent]
	var chair := plan[guy.parent]
	var weak := CartCheck.of(plan).handling
	var buy := func(type: String, onto: int) -> bool:
		return blueprint.apply(["add", type, Vector3.ZERO, Vector3.ZERO, onto])
	_expect(buy.call("steering_wheel", stool.id), "a steering wheel goes on a seat")
	_expect(_count_wheels(plan) == 1 and shop.pile.metal == 20, "it replaces the old one: %s" % shop.pile)
	_expect(CartCheck.of(plan).handling.control > weak.control * 2.0, "and steers better")
	_expect(CartCheck.of(plan).handling.steadiness > weak.steadiness + 0.2, "and more steadily")
	_expect(not buy.call("race_wheel", plan[0].id), "it doesn't go on the floor")
	var wheel := plan[DriverSeat.find_wheel(plan)]
	_expect(blueprint.apply(["move", wheel.id, Vector3.ZERO, Vector3.ZERO, chair.id]), "it can go to another seat")
	_expect(plan[driver.parent] == chair, "the driver goes along")
	_expect(plan[guy.parent] == stool, "and the Little Guy swaps seats")
	var gaps := [driver.at.distance_to(chair.at), guy.at.distance_to(stool.at)]
	_expect(gaps.max() < 1.0, "both sit on their new seats")
	_expect(blueprint.apply(["sell", wheel.id]) and shop.pile.metal == 25, "you can sell it: %s" % shop.pile)
	_expect(_count_wheels(plan) == 1 and wheel.type == DriverSeat.FREE, "and the free one comes back")
	_expect(not blueprint.apply(["sell", plan[DriverSeat.find_wheel(plan)].id]), "which can't be sold")


## Before there was one steering wheel on the driver's seat, carts had none, or several anywhere.
func _check_old_cart() -> void:
	var rows := StarterCarts.rows("Box").filter(func(row: Array) -> bool: return row[0] != DriverSeat.FREE)
	var shop := Shop.new()
	_expect(_is_settled(Blueprint.new(PlannedPart.from_rows(rows), shop).plan), "an old cart gets a steering wheel")
	var at := rows.size()
	rows.append(["handlebars", Vector3(0, 0.5, 0), 0])
	rows.append(["race_wheel", Vector3(1, 0.5, 0), 0])
	rows.append(["plank", Vector3(0, 1, 0), at])
	shop.pile = {}
	var plan := Blueprint.new(PlannedPart.from_rows(rows), shop).plan
	_expect(_is_settled(plan), "several become one")
	_expect(plan[DriverSeat.find_wheel(plan)].type == "race_wheel", "and it keeps the best")
	_expect(shop.pile == {"metal": 4, "electrical": 1}, "and gives back the scrap of the others")
	_expect(PlanTree.find_type(plan, "plank") >= 0 and PlanTree.is_sound(plan), "what was stuck to them stays")


func _is_settled(plan: Array[PlannedPart]) -> bool:
	var driver := plan[PlanTree.find_type(plan, "driver")]
	return _count_wheels(plan) == 1 and plan[DriverSeat.find_wheel(plan)].parent == driver.parent


func _count_wheels(plan: Array[PlannedPart]) -> int:
	return plan.filter(func(part: PlannedPart) -> bool: return part.def().is_steering()).size()


func _check_saving() -> void:
	var shop := Shop.new()
	shop.earn({"bone": 3, "cash": 50}, "wheel")
	shop.unlock("bicycle_wheel")
	var copy := Shop.new()
	copy.unpack(shop.pack())
	_expect(copy.pack() == shop.pack(), "a saved shop comes back the same")
	copy.unpack({"pile": {"gold": 5}})
	copy.unpack("nonsense")
	copy.unpack({"pile": {}, "spares": {}, "specials": [], "unlocked": 3})
	_expect(copy.pack() == shop.pack(), "a damaged save changes nothing")


func _check_too_late() -> void:
	var shop := Shop.new()
	var unlock := ["unlock", "bicycle_wheel"]
	shop.pile = shop.unlock_price(unlock[1])
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), shop)
	_expect(blueprint.apply(unlock) and not blueprint.apply(unlock), "two people can't both pay for the same unlock")
	_expect(shop.pile.cash == 0 and TooLate.words(shop, unlock) == "", "and that is fine with both")
	_expect(TooLate.words(shop, ["unlock", "spike"]) == TooLate.PAID, "but one who came too late for the cash hears it")
	_expect(TooLate.words(shop, ["sell", 9999]) == TooLate.GONE, "and so does one who sells what is gone")


func _check_every_part() -> void:
	for type in PartLibrary.for_building():
		var def := PartLibrary.find(type)
		_expect(Materials.is_amount(Dictionary(def.cost)), type + " has a sensible price")
		var cost := Materials.total(def.cost)
		if cost and Materials.total(Shop.new().sale_value(type)) >= cost:
			_expect(false, type + " sells for less than it costs")
		if cost and Materials.total(ScrapValue.of_part(def)) > cost:
			_expect(false, type + " isn't worth more as scrap")


func _expect(is_true: bool, what: String) -> void:
	print(("ok      " if is_true else "FAILED  ") + what)
	_failed += int(not is_true)
