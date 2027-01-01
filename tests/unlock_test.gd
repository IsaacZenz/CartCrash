class_name UnlockTest
extends PretendPlayer
## Checks cash and the branches: what can be unlocked when, and doing it at the stand with a
## pretend mouse.
## godot --headless --fixed-fps 60 -- --unlock


## A cart can't roll without these, and boosters start with the free panel that fires them.
const NEEDED := [
	PartDef.Family.WHEELS, PartDef.Family.STEERING, PartDef.Family.BASES, PartDef.Family.SEATS,
	PartDef.Family.BOOSTERS,
]


static func from_command_line(game: Node) -> UnlockTest:
	return UnlockTest.new(game) if "--unlock" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	_check_branches()
	_check_steps()
	_check_no_free_one()
	_check_rival_part()
	_check_old_save()
	_check_cash_on_the_ground()
	_check_prize()
	await _check_stand()
	_finish("UNLOCK")


func _check_branches() -> void:
	var wheels := Branches.places(PartDef.Family.WHEELS)
	_expect(wheels.wood_wheel == Vector2(0, 1.25), "a branch that splits starts in the middle: %s" % wheels)
	_expect(wheels.little_wheel == Vector2(2, 0) and wheels.cable_spool == Vector2(1, 2), "each path has a row")
	for family: PartDef.Family in ShopPanel.FAMILIES:
		var starter := PartLibrary.find(Branches.after("", family)[0])
		var is_open := starter.unlock_price == 0
		_expect(is_open == (family in NEEDED or family == PartDef.Family.BUILDING),
			"%s start open only if you can't do without" % ShopPanel.FAMILIES[family])
		_expect(starter.cost.is_empty() == (family in NEEDED), "and free only if a cart needs them")
		# Swivels only do something for two, so they can wait.
		if family != PartDef.Family.SWIVELS:
			_expect(starter.unlock_price <= 5 and Materials.total(starter.cost) <= 2, "and cheap otherwise")
		var spots := Branches.places(family).values()
		_expect_quietly(spots.all(func(spot: Vector2) -> bool: return spot.y <= 2.0 and spot.x <= 6.0),
			"a tab fits without scrolling")
		_expect(spots.all(func(spot: Vector2) -> bool: return spots.count(spot) == 1), "and nothing overlaps")
	for type in PartLibrary.for_building():
		var def := PartLibrary.find(type)
		_expect(Branches.places(def.family).has(type), type + " is in the shop")
		_expect(def.unlock_price == 0 or not def.cost.is_empty(), type + " costs something after unlocking")
		if def.comes_after:
			_expect(PartLibrary.find(def.comes_after).family == def.family, type + " comes after something")


func _check_steps() -> void:
	var shop := Shop.new()
	shop.pile = {"cash": 95, "metal": 20}
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), shop)
	_expect(not shop.can_take("bicycle_wheel"), "materials alone don't buy a locked part")
	_expect(not blueprint.apply(["unlock", "wheel"]), "you can't skip a step")
	_expect(blueprint.apply(["unlock", "bicycle_wheel"]) and shop.pile.cash == 65, "unlocking costs cash")
	_expect(not blueprint.apply(["unlock", "bicycle_wheel"]), "but only once")
	_expect(_add(blueprint, "bicycle_wheel") and shop.pile.metal == 20, "the first one is free")
	_expect(_add(blueprint, "bicycle_wheel") and shop.pile.metal == 14, "the next one costs materials")
	_expect(blueprint.apply(["unlock", "wheel"]) and shop.pile.cash == 5, "then comes the next step")
	_expect(not blueprint.apply(["unlock", "little_wheel"]), "no credit")
	blueprint.apply(["undo"])
	_expect(shop.pile.cash == 65 and not shop.is_unlocked("wheel"), "undo gives the cash back")
	_expect(shop.is_unlocked("bicycle_wheel"), "and leaves the step before alone")


## Nobody would ever pay for something a cart has only one of, if the first one was free.
func _check_no_free_one() -> void:
	for type in ["handlebars", "aluminum_base"]:
		var shop := Shop.new()
		shop.pile = {"cash": 90}
		shop.unlock(type)
		_expect(shop.is_unlocked(type) and not shop.can_take(type), type + " costs materials right away")


func _check_rival_part() -> void:
	var shop := Shop.new()
	shop.pile = {"metal": 100, "electrical": 100}
	shop.earn({}, "race_wheel")
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), shop)
	var seat := blueprint.plan[DriverSeat.find_wheel(blueprint.plan)].parent
	var add := ["add", "race_wheel", Vector3.ZERO, Vector3.ZERO, blueprint.plan[seat].id]
	_expect(blueprint.apply(add), "a rival's part works while it is locked")
	_expect(not shop.can_take("race_wheel") and not shop.is_unlocked("race_wheel"), "but only that one")


func _check_old_save() -> void:
	var shop := Shop.new()
	shop.unpack({"pile": {"wood": 3}, "owned": {"wheel": true}, "spares": {}, "specials": ["wheel", "deck"]})
	_expect(shop.pile == {"wood": 3} and shop.specials == ["wheel"], "materials from an older version are kept")
	_expect(not shop.can_unlock("bicycle_wheel"), "and there is no cash yet")
	shop.unpack({"pile": {}, "unlocked": {"log_ram": true}, "spares": {}, "specials": ["deck"]})
	_expect(shop.is_unlocked("plank_bumper"), "what came before something unlocked is unlocked too")


func _check_cash_on_the_ground() -> void:
	var cash := 0
	for number in 2000:
		var look := ScrapLooks.pick(hash(number), RivalCarts.MOST_ELECTRICAL)
		cash += int(look.material == "cash")
		_expect_quietly(look.material != "bone", "bones only come from limbs")
		look.model.free()
	_expect(cash > 80 and cash < 200, "about 7 in 100 pieces are cash: %d of 2000" % cash)


func _check_prize() -> void:
	var before: int = _game.duel.shop.pile.get("cash", 0)
	_game.run.decided.emit(true)
	_expect(_game.duel.shop.pile.get("cash", 0) == before, "no prize while their Little Guy sits")
	var rival: Cart = _game.run.rival
	for part in rival.parts.filter(func(p: CartPart) -> bool: return p.is_little_guy()):
		part.detach()
	_game.run.decided.emit(true)
	_expect(_game.duel.shop.pile.cash == before + Duel.PRIZE, "beating the first rival pays $%d" % Duel.PRIZE)


func _check_stand() -> void:
	var shop: Shop = _game.duel.shop
	shop.pile = {"cash": 75, "wood": 14, "metal": 10}
	shop.specials = ["pipe", "lance"]
	_game.open_build()
	# With a screen, the parts get their pictures now. The hill would only slow that down.
	get_viewport().disable_3d = true
	await _wait(110 if _shots else 10)
	get_viewport().disable_3d = false
	RenderingServer.render_loop_enabled = false
	var workshop: Workshop = _game.build.workshop
	workshop._builder.position = Workshop.STAND * 0.75
	await _wait(3)
	await _key(KEY_E)
	_expect(workshop._panel.is_open(), "the shop is open")
	workshop._panel._tabs.open(workshop._panel._spares.get_parent())
	await _shoot("deals")
	workshop._panel._tabs.open(workshop._panel._branches[0])
	await _press("wheel")
	_expect(not shop.is_unlocked("wheel"), "a locked step does nothing")
	await _press("bicycle_wheel")
	_expect(shop.is_unlocked("bicycle_wheel") and shop.pile.cash == 45, "a click unlocks the next step")
	_expect(workshop._panel.is_open(), "and the shop stays open")
	_expect(workshop._stand.keeper.pose.is_busy(), "the shopkeeper cheers")
	await _wait(25)
	await _shoot("cheer")
	await _shoot("branches_after")
	await _press("pole")
	await _shoot("building")
	await _press("handlebars")
	_expect(shop.pile.cash == 5, "the other branch shares the cash")
	await _press("bicycle_wheel")
	_expect(not workshop._panel.is_open() and not workshop._hands.held.is_empty(), "then a click takes it")


## Clicks a part in one of the branches.
func _press(type: String) -> void:
	var panel: ShopPanel = _game.build.workshop._panel
	for branch in panel._branches:
		var button := branch.button_of(type)
		if not button:
			continue
		panel._tabs.open(branch)
		await _wait(2)
		panel._scroll.ensure_control_visible(button)
		await _wait(2)
		await _click_on(button)


func _add(blueprint: Blueprint, type: String) -> bool:
	return blueprint.apply(["add", type, Vector3(0, 1, 0), Vector3.ZERO, blueprint.plan[0].id])


## Only says something when it is wrong.
func _expect_quietly(is_true: bool, what: String) -> void:
	if not is_true:
		_expect(false, what)
