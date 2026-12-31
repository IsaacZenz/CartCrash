class_name SpecialTest
extends PretendBuilder
## Checks the special buys: what can be one, what it costs and that there is only one of each.
## godot --headless --fixed-fps 60 -- --special


static func from_command_line(game: Node) -> SpecialTest:
	return SpecialTest.new(game) if "--special" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	_check_special_buys()
	await _check_stand()
	_finish("SPECIAL")


func _check_special_buys() -> void:
	var shop := Shop.new()
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), shop)
	shop.specials = ["wheel", "beam"]
	shop.pile = {"metal": 30}
	_expect(not shop.can_unlock("wheel") and _add(blueprint, "wheel"), "a special buy can be a locked part")
	_expect(shop.pile == {"metal": 26}, "for half the materials and no cash: %s" % shop.pile)
	_expect(not shop.is_unlocked("wheel") and not _add(blueprint, "wheel"), "just the one, and it stays locked")
	var copy := Shop.new()
	copy.unpack(shop.pack())
	_expect(not copy.is_special("wheel") and copy.is_special("beam"), "a saved game knows which is gone")
	blueprint.apply(["undo"])
	_expect(shop.is_special("wheel") and shop.pile.metal == 30, "undo brings it back")
	shop.unlocked["wheel"] = true
	_expect(_add(blueprint, "wheel") and shop.price("wheel") == {"metal": 8}, "the next has its normal price")
	_check_restocking()


func _check_restocking() -> void:
	var shop := Shop.new()
	for type in ["plank_bumper", "log_ram", "beam", "bicycle_wheel"]:
		shop.unlocked[type] = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var open := 0
	for i in 200:
		shop.restock(rng)
		_expect_quietly(shop.specials.size() == 2 and shop.specials[0] != shop.specials[1], "two special buys")
		_expect_quietly(not shop.specials.any(func(type: String) -> bool:
			return PartLibrary.find(type).is_base()), "never a cart base")
		open += shop.specials.filter(shop.is_unlocked).size()
	_expect(open > 80 and open < 320, "some special buys are locked parts and some aren't: %d of 400 open" % open)


func _check_stand() -> void:
	var shop: Shop = _game.duel.shop
	shop.pile = {"wood": 14}
	shop.specials = ["pipe", "mattress"]
	_game.open_build()
	var workshop := _shop()
	workshop._builder.position = Workshop.STAND * 0.75
	await _wait(10)
	await _key(KEY_E)
	await _click_on(workshop._panel._sale._buttons[1])
	_expect(not workshop._hands.held.is_empty(), "a click takes a special buy, though it is locked")
	await _look(Vector3(2.4, 0, 0.5), Vector3(0, 0.1, 0.4))
	await _click(MOUSE_BUTTON_LEFT)
	_expect(shop.sold.has("mattress") and shop.pile.wood == 10, "sticking it on pays for it: %s" % shop.pile)
	_expect(workshop._hands.held.is_empty(), "and your hands are empty after")
	workshop._builder.position = Workshop.STAND * 0.75
	await _wait(3)
	await _key(KEY_E)
	_expect(workshop._panel._sale._buttons[1].disabled, "then it is sold out")
	await _shoot("sold_out")


func _add(blueprint: Blueprint, type: String) -> bool:
	return blueprint.apply(["add", type, Vector3(0, 1, 0), Vector3.ZERO, blueprint.plan[0].id])


## Only says something when it is wrong.
func _expect_quietly(is_true: bool, what: String) -> void:
	if not is_true:
		_expect(false, what)
