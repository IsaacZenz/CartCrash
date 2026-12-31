class_name BaseTest
extends PretendPlayer
## Checks weight limits, changing the base and selling, first as sums and then in the workshop
## with a pretend mouse.
## godot --headless --fixed-fps 60 -- --bases


static func from_command_line(game: Node) -> BaseTest:
	return BaseTest.new(game) if "--bases" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	_check_limit()
	_check_too_heavy_already()
	_check_changing()
	_check_breaking()
	_check_selling()
	RichShop.fill(_game.duel.shop)
	_game.open_build()
	await _wait(120 if _shots else 10)
	RenderingServer.render_loop_enabled = false
	await _check_stand()
	await _check_holding_base()
	_finish("BASES")


func _check_limit() -> void:
	var blueprint := Blueprint.new(StarterCarts.plan("Box"))
	var plan := blueprint.plan
	var free := WeightLimit.limit_of(plan) - WeightLimit.load_of(plan)
	_expect(is_equal_approx(free, 73.0), "the first cart has 73 kg to spare: %.1f" % free)
	_expect(_add(blueprint, "counterweight") and not _add(blueprint, "log_ram"), "too heavy a part is refused")
	_expect(_add(blueprint, "barrel") == false and _add(blueprint, "mattress"), "but a lighter one still goes on")
	_expect(_add(blueprint, "plank") and WeightLimit.load_of(plan) == 140.0, "exactly full is fine")
	var ram := _find(plan, "counterweight")
	_expect(blueprint.apply(["move", ram.id, Vector3(0, 1, 1), Vector3.ZERO, plan[0].id]), "a full cart can be rearranged")
	_expect(not _add(blueprint, "race_wheel", _find(plan, "driver").parent), "a heavier steering wheel counts too")


## Carts from before there were limits.
func _check_too_heavy_already() -> void:
	var rows := StarterCarts.rows("Box")
	for i in 5:
		rows.append(["counterweight", Vector3(0, 0.4 + i * 0.5, -0.9), 1])
	var blueprint := Blueprint.new(PlannedPart.from_rows(rows))
	var plan := blueprint.plan
	_expect(plan.size() == rows.size(), "a cart that is over the limit keeps every part")
	_expect("More than its base" in " ".join(CartCheck.of(plan).warnings), "there is a warning")
	_expect(not _add(blueprint, "spike"), "nothing more goes on")
	_expect(blueprint.apply(["move", plan[-1].id, Vector3(0, 1, 1), Vector3.ZERO, plan[0].id]), "parts can be moved")
	_expect(_add(blueprint, "aluminum_base"), "a better base helps, even if it isn't enough")
	_expect(not _add(blueprint, "deck"), "going back would make it worse")
	for i in 3:
		_expect(blueprint.apply(["remove", plan[-1].id]), "parts can go")
	_expect(_add(blueprint, "spike") and plan.size() == rows.size() - 2, "and then there is room again")


func _check_changing() -> void:
	var shop := Shop.new()
	shop.pile = {"cash": 500, "metal": 40, "electrical": 10}
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), shop)
	var plan := blueprint.plan
	plan[1].health = 0.4
	var before := plan.size()
	_expect(not _add(blueprint, "aluminum_base"), "a better base is locked at first")
	blueprint.apply(["unlock", "aluminum_base"])
	_expect(_add(blueprint, "aluminum_base") and shop.pile.metal == 40, "the first one is free")
	_expect(plan.size() == before and plan[1].type == "aluminum_base", "every piece is changed, and the rest stays")
	_expect(plan[1].health == 1.0 and PlanTree.is_sound(plan), "and it is good as new")
	_expect(not _add(blueprint, "aluminum_base"), "the same base again is refused")
	_expect(_add(blueprint, "deck") and shop.pile.metal == 52, "the old base is traded in for half: %s" % shop.pile)
	blueprint.apply(["undo"])
	_expect(plan[0].type == "aluminum_base" and shop.pile.metal == 40, "undo works for bases")
	_expect(not blueprint.apply(["sell", plan[0].id]), "the base itself can't be sold")


## An upgraded base is never lost.
func _check_breaking() -> void:
	var plan := StarterCarts.plan("Box")
	CartBase.change(plan, "junker_base")
	var cart := Cart.new(plan, "blue", Color.WHITE)
	cart.parts[1].detach()
	var wear := {}
	for type: String in ["deck", "junker_base"]:
		CartBase.change(plan, type)
		var other := Cart.new(plan, "blue", Color.WHITE)
		for part: CartPart in [other.parts[3], other.parts[8]]:
			part.wear(part.strength)
		wear[type] = [1.0 - other.parts[3].health, 1.0 - other.parts[8].health]
		other.free()
	_expect(is_equal_approx(wear.deck[0], wear.junker_base[0] * 1.7), "parts on a better base wear less: %s" % wear)
	_expect(wear.deck[1] == wear.junker_base[1], "but the Little Guy holds on the same")
	var after := PatchUp.of(cart, RandomNumberGenerator.new()).plan
	_expect(after[1].type == "junker_base", "a piece of a better base comes back")
	var scrap := ScrapValue.of_part(cart.parts[1].def)
	_expect(Materials.total(scrap) == 1, "so what broke off is worth very little: %s" % scrap)
	cart.free()


func _check_selling() -> void:
	var shop := Shop.new()
	shop.pile = {"wood": 20, "metal": 20}
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), shop)
	var plan := blueprint.plan
	_add(blueprint, "plank")
	var plank := plan[-1]
	blueprint.apply(["add", "spike", Vector3(0, 1.2, 0), Vector3.ZERO, plank.id])
	_expect(shop.pile == {"wood": 16, "metal": 15}, "both are paid for")
	_expect(blueprint.apply(["sell", plank.id]), "a part can be sold")
	_expect(shop.pile == {"wood": 18, "metal": 18}, "with what hangs from it, for half: %s" % shop.pile)
	blueprint.apply(["undo"])
	_expect(shop.pile == {"wood": 16, "metal": 15} and _find(plan, "spike") != null, "undo buys them back for the same")
	shop.pile = {"wood": 1}
	var board := _find(plan, "low_board")
	_expect(blueprint.apply(["sell", board.id]) and shop.pile == {"wood": 1}, "free parts sell for nothing")
	_expect(not blueprint.apply(["sell", plan[_find(plan, "little_guy").parent].id]), "a seat with someone on it stays")
	_expect(not blueprint.apply(["sell", 9999]) and not blueprint.apply(["sell", "plank"]), "nonsense is refused")


func _check_stand() -> void:
	var shop: Shop = _game.duel.shop
	_shop().edit_wanted.emit(["add", "fridge", Vector3(0, 0.71, 0.5), Vector3.ZERO, _plan()[0].id])
	await _wait(4)
	shop.pile = {"metal": 0, "electrical": 0}
	# On clearance it would be worth less.
	shop.specials = []
	await _look(Vector3(2.4, 0, 0.5), Vector3(0, 0.71, 0.5))
	await _click(MOUSE_BUTTON_RIGHT)
	_expect(_hands().held.def() == PartLibrary.find("fridge"), "the fridge is in your hands")
	_expect(not _shop()._seller._prompt.visible, "no offer while you look at the cart")
	await _face_keeper()
	_expect(_shop()._seller._prompt.visible, "the shopkeeper makes an offer")
	await _shoot("offer")
	await _key(KEY_E)
	_expect(shop.pile.metal == 6 and shop.pile.electrical == 2, "E sells it: %s" % shop.pile)
	_expect(_hands().held.is_empty() and _find(_plan(), "fridge") == null, "and it is gone")
	_expect(not _shop()._panel.is_open(), "the list stays closed")
	await _shoot("sold")
	await _key(KEY_E)
	_expect(_shop()._panel.is_open(), "with empty hands, E opens the list")
	_shop()._panel._scroll.ensure_control_visible(_shop()._panel._branches[2])
	await _shoot("bases_in_shop")
	await _key(KEY_ESCAPE)
	await _look(Vector3(2.4, 0, 0.4), _find(_plan(), "little_guy").at)
	await _click(MOUSE_BUTTON_RIGHT)
	await _face_keeper()
	await _shoot("refused")
	await _key(KEY_E)
	_expect(not _hands().held.is_empty(), "he doesn't buy a seat with the Little Guy on it")
	await _click(MOUSE_BUTTON_RIGHT)
	_expect(_hands().held.is_empty() and not _shop()._seller._prompt.visible, "right click puts it back")


func _check_holding_base() -> void:
	RichShop.fill(_game.duel.shop)
	for type: String in ["aluminum_base", "junker_base", "banana_base"]:
		_shop()._on_part_picked(type)
		await _look(Vector3(3.6, 0, -2.4), Vector3(4, 0, -6))
		await _shoot("holding_" + type)
		await _look(Vector3(3.6, 0, -2.4), Vector3(0.7, 0.05, 0.5))
		_expect(_hands().problem == "", "it goes under the cart: " + _hands().problem)
		await _shoot("aiming_" + type)
		await _click(MOUSE_BUTTON_LEFT)
		_expect(_plan()[2].type == type and _hands().held.is_empty(), type + " is under the cart")
		await _shoot("on_" + type)
	_shop()._on_part_picked("deck")
	for i in 6:
		_shop().edit_wanted.emit(["add", "counterweight", Vector3(0, 1 + i * 0.5, 0), Vector3.ZERO, _plan()[0].id])
	await _look(Vector3(3.6, 0, -2.4), Vector3(0.7, 0.05, 0.5))
	_expect("too heavy" in _hands().problem, "you see why it doesn't fit: " + _hands().problem)
	await _shoot("too_heavy")
	await _click(MOUSE_BUTTON_LEFT)
	_expect(_plan()[0].type == "banana_base", "and a click does nothing")


func _face_keeper() -> void:
	await _look(Workshop.STAND * 0.62, Workshop.STAND + Vector3(0, 0.3, 0))


func _add(blueprint: Blueprint, type: String, onto := 0) -> bool:
	return blueprint.apply(["add", type, Vector3(0, 1, 0), Vector3.ZERO, blueprint.plan[onto].id])


func _find(plan: Array[PlannedPart], type: String) -> PlannedPart:
	var index := PlanTree.find_type(plan, type)
	return plan[index] if index >= 0 else null


func _shop() -> Workshop:
	return _game.build.workshop


func _hands() -> Hands:
	return _shop()._hands


func _plan() -> Array[PlannedPart]:
	return _shop().plan


## Stands somewhere and looks at a spot, measured from the middle of the deck.
func _look(from: Vector3, at: Vector3) -> void:
	_shop()._builder.position = from
	_shop()._builder.velocity = Vector3.ZERO
	_shop()._builder.reset_physics_interpolation()
	await _wait(2)
	_shop()._builder.camera.look_at(_shop().cart.to_global(at))
	await _wait(3)
