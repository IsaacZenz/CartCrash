class_name ShopTest
extends Node
## Checks the sums behind the stand: prices, clearance, spares, undo and saving.
## godot --headless --fixed-fps 60 -- --shop

var _failed := 0


static func from_command_line(_game: Node) -> ShopTest:
	return ShopTest.new() if "--shop" in OS.get_cmdline_user_args() else null


func follow(_run: CrashRun) -> void:
	pass


func _ready() -> void:
	_check_prices()
	_check_building()
	_check_saving()
	_check_counter()
	_check_every_part()
	print("SHOP " + ("%d checks failed" % _failed if _failed else "all good"))
	get_tree().quit(mini(_failed, 1))


func _check_prices() -> void:
	var shop := Shop.new()
	shop.pile = {"wood": 0, "metal": 20}
	_expect(shop.price("wheel") == {"metal": 8}, "a new part has its full price")
	_expect(shop.can_take("wheel") and not shop.can_take("plank"), "you need the right material")
	_expect(shop.can_take("wood_wheel"), "a wooden wheel is free")
	shop.take("wheel")
	_expect(shop.pile.metal == 12 and shop.price("wheel") == {"metal": 6}, "buying it again costs less")
	_expect(not shop.is_in_stock("fridge"), "junk isn't always for sale")
	shop.specials = ["fridge"]
	_expect(shop.price("fridge") == {"metal": 6, "electrical": 2}, "clearance is half price")
	shop.earn({}, "saw_blade")
	_expect(shop.can_take("saw_blade") and shop.price("saw_blade").is_empty(), "a perfect part is free")
	shop.take("saw_blade")
	_expect(not shop.can_take("saw_blade"), "but only once")
	shop.restock(RandomNumberGenerator.new())
	_expect(shop.specials.size() == Shop.ODD_SPECIALS + Shop.PLAIN_SPECIALS, "clearance is restocked")


func _check_building() -> void:
	var shop := Shop.new()
	shop.pile = {"wood": 9}
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), shop)
	var deck := blueprint.plan[0].id
	var plank := ["add", "plank", Vector3(0, 1, 0), Vector3.ZERO, deck]
	_expect(blueprint.apply(plank) and shop.pile.wood == 5, "sticking a part on pays for it")
	blueprint.apply(["undo"])
	_expect(shop.pile.wood == 9 and shop.owned.is_empty(), "undo gives everything back")
	blueprint.apply(plank)
	blueprint.apply(["remove", blueprint.plan[-1].id])
	_expect(shop.pile.wood == 7, "throwing it away gives half back")
	shop.pile.wood = 1
	_expect(not blueprint.apply(plank), "no credit")


func _check_saving() -> void:
	var shop := Shop.new()
	shop.earn({"bone": 3}, "wheel")
	var copy := Shop.new()
	copy.unpack(shop.pack())
	_expect(copy.pack() == shop.pack(), "a saved shop comes back the same")
	copy.unpack({"pile": {"gold": 5}})
	copy.unpack("nonsense")
	_expect(copy.pack() == shop.pack(), "a damaged save changes nothing")


func _check_counter() -> void:
	var counter := Counter.new()
	_expect(counter.ask(1, true) and not counter.ask(7, true), "one customer at a time")
	_expect(not counter.ask(7, false) and counter.ask(1, false) and counter.ask(7, true), "then the next one")


func _check_every_part() -> void:
	for type in PartLibrary.for_building():
		var def := PartLibrary.find(type)
		_expect(Materials.is_amount(Dictionary(def.cost)), type + " has a sensible price")
		var back := Materials.total(ScrapValue.of_part(def))
		if not def.cost.is_empty() and back >= Materials.total(def.cost):
			_expect(false, type + " gives back less than it costs")


func _expect(is_true: bool, what: String) -> void:
	print(("ok      " if is_true else "FAILED  ") + what)
	_failed += int(not is_true)
