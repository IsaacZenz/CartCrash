class_name ClearTest
extends PretendBuilder
## Sells a whole cart at once, first as sums and then in the shop with a pretend mouse.
## godot --headless --fixed-fps 60 -- --clear


static func from_command_line(game: Node) -> ClearTest:
	return ClearTest.new(game) if "--clear" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	_check_sums()
	_check_crew()
	RichShop.fill(_game.duel.shop)
	_game.open_build()
	await _wait(120 if _shots else 10)
	RenderingServer.render_loop_enabled = false
	await _check_shop()
	_finish("CLEAR")


func _check_sums() -> void:
	var shop := Shop.new()
	RichShop.fill(shop)
	shop.pile = {"wood": 40, "metal": 100, "electrical": 40}
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), shop)
	var plan := blueprint.plan
	for type: String in ["aluminum_base", "beam", "spike"]:
		blueprint.apply(["add", type, Vector3(0, 1, 0), Vector3.ZERO, plan[0].id])
	var seat := plan[PlanTree.find_type(plan, "driver")].parent
	blueprint.apply(["add", "race_wheel", Vector3.ZERO, Vector3.ZERO, plan[seat].id])
	plan[1].health = 0.5
	plan[PlanTree.find_type(plan, "little_guy")].health = 0.6
	var before := shop.pile.duplicate()
	var size := plan.size()
	var worth := Sale.worth(shop, BlankCart.going(plan))
	_expect(Materials.total(worth) > 0, "the cart is worth something: %s" % worth)
	_expect(blueprint.apply(["sell_all", "june"]), "the whole cart can be sold")
	Materials.add(before, worth)
	_expect(shop.pile == before, "for the sum of its parts: %s" % shop.pile)
	var names := _names(plan)
	_expect(names == _names_of_blank("aluminum_base"), "the base, two pails and the pot lid stay: %s" % [names])
	_expect(PlanTree.is_sound(plan), "and that is a cart")
	_expect(plan[1].health == 0.5, "the base is as worn as it was")
	_expect(plan[PlanTree.find_type(plan, "little_guy")].health == 0.6, "and so is the Little Guy's grip")
	_expect(plan.all(func(part: PlannedPart) -> bool: return part.id > 0), "everything can be picked up")
	_expect(not blueprint.apply(["sell_all", "june"]), "there is nothing left to sell")
	_expect(blueprint.apply(["undo"]) and plan.size() == size, "one undo brings it all back")
	_expect(Materials.total(shop.pile) == Materials.total(before) - Materials.total(worth), "and takes the materials")
	_expect(not blueprint.apply(["sell_all"]) and not blueprint.apply(["sell_all", 3]), "nonsense is refused")
	_expect(GearTrade.is_for_someone_else(["sell_all", "june"], "hank"), "nobody sells it in someone else's name")


func _check_crew() -> void:
	var plan := StarterCarts.plan("Brick")
	CrewSeats.fit(plan, 4)
	var cart := Blueprint.new(plan)
	cart.apply(["add", "wooden_swivel", Vector3(0, 1.4, 0), Vector3.ZERO, cart.plan[0].id])
	_expect(cart.apply(["sell_all", "june"]), "a cart with four people can be sold")
	_expect(PlanTree.passengers(cart.plan).size() == 3 and PlanTree.is_sound(cart.plan), "and everyone still has a seat")
	var at := {}
	for part in cart.plan:
		at[part.at.snapped(Vector3.ONE * 0.01)] = true
	_expect(at.size() == cart.plan.size(), "of their own")


func _check_shop() -> void:
	var shop: Shop = _game.duel.shop
	var panel := _shop()._panel
	var clear: ClearOut = _shop()._seller.get_child(-1)
	_shop().edit_wanted.emit(["add", "fridge", Vector3(0, 0.71, 0.5), Vector3.ZERO, _plan()[0].id])
	await _wait(4)
	shop.pile = {"wood": 0, "metal": 0, "electrical": 0}
	var size := _plan().size()
	await _look(Workshop.STAND * 0.62, Workshop.STAND + Vector3(0, 0.3, 0))
	await _key(KEY_E)
	await _shoot("shop")
	await _click_on(panel._clear)
	_expect(clear.box.visible and _plan().size() == size, "the button asks first")
	_expect("6 metal" in clear.box._about.text, "it says what you get: " + clear.box._about.text)
	await _shoot("sure")
	await _key(KEY_ESCAPE)
	_expect(not clear.box.visible and panel.is_open() and _plan().size() == size, "Esc goes back to the shop")
	await _click_on(panel._clear)
	await _click_on(clear.box._no)
	_expect(not clear.box.visible and _plan().size() == size, "and so does keeping it")
	await _click_on(panel._clear)
	await _click_on(clear.box._yes)
	_expect(_plan().size() == 8 and shop.pile.metal == 6, "then it is sold: %s" % shop.pile)
	_expect(not panel.is_open() and _shop()._builder.has_control, "and you can start building")
	_expect("sold the whole cart" in _shop()._hud._news._words.text, "everyone is told: " + _shop()._hud._news._words.text)
	await _look(Vector3(3.6, 0, -2.4), Vector3(0, 0.3, 0))
	await _shoot("blank")
	await _look(Workshop.STAND * 0.62, Workshop.STAND + Vector3(0, 0.3, 0))
	await _key(KEY_E)
	await _click_on(panel._clear)
	_expect(not clear.box.visible and "nothing" in panel._about.text, "an empty cart has nothing to sell")
	await _key(KEY_ESCAPE)
	await _key(KEY_Z)
	_expect(_plan().size() == size and shop.pile.metal == 0, "Z brings it back")


func _names(plan: Array[PlannedPart]) -> Array:
	var names := plan.map(func(part: PlannedPart) -> String: return part.type)
	names.sort()
	return names


func _names_of_blank(base: String) -> Array:
	var names := [base, base, base, "bucket", "bucket", "driver", "little_guy", "pot_lid_wheel"]
	names.sort()
	return names
