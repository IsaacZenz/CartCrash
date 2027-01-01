class_name GearTest
extends PretendBuilder
## Buys gear with a pretend mouse, then crashes once and tries every piece of it on foot.
## godot --headless --fixed-fps 60 -- --gear

var _run: CrashRun


static func from_command_line(game: Node) -> GearTest:
	return GearTest.new(game) if "--gear" in OS.get_cmdline_user_args() else null


func follow(run: CrashRun) -> void:
	_run = run
	run.player_pilot = AimingPilot.new(run.rival, 0.0)


func _ready() -> void:
	seed(6)
	_game.duel.rng.seed = 6
	await _wait(5)
	_check_sums()
	_game.duel.shop.pile.cash = 170
	_game.open_build()
	# With a screen, this is also when the shop gets its pictures.
	await _wait(60 if _shots else 10)
	RenderingServer.render_loop_enabled = false
	await _check_shop()
	_game.build.finish()
	await _wait(2)
	_expect(_run.setup.gear == {"blue": {"driver": "bat"}}, "you take it along: %s" % _run.setup.gear)
	_game.start_ride()
	await _wait(20)
	await _shoot("riding")
	while _run.phase != CrashRun.Phase.SCAVENGE:
		await _wait(1)
	var tries := GearTries.new(self)
	await tries.all()
	_finish("GEAR")


func _check_sums() -> void:
	var shop := Shop.new()
	shop.pile = {"cash": 200}
	var blueprint := Blueprint.new(StarterCarts.plan("Box"), shop)
	_expect(blueprint.apply(["buy_gear", "vacuum", "june"]) and shop.pile.cash == 100, "gear costs cash")
	_expect(not blueprint.apply(["buy_gear", "bat", "june"]), "there is one slot")
	_expect(blueprint.apply(["buy_gear", "bat", "hank"]), "but everyone has their own")
	_expect(blueprint.apply(["sell_gear", "june"]) and shop.pile.cash == 90, "selling gives half back")
	_expect(not blueprint.apply(["sell_gear", "june"]), "once")
	_expect(blueprint.apply(["undo"]) and shop.gear.get("june") == "vacuum" and shop.pile.cash == 40, "undo works too")
	_expect(not blueprint.apply(["buy_gear", "bat", "otis"]), "no credit")
	_expect(not blueprint.apply(["buy_gear", "../x", "otis"]), "no gear that doesn't exist")
	_expect(not blueprint.apply(["buy_gear", "bat", 3]), "no nonsense")
	var copy := Shop.new()
	copy.unpack(shop.pack())
	_expect(copy.gear == {"june": "vacuum", "hank": "bat"}, "it is saved")
	var old := shop.pack()
	old.gear = {"june": "jetpack", "nobody": "bat", 4: []}
	copy.unpack(old)
	_expect(copy.gear.is_empty(), "unknown gear is left out")
	old.erase("gear")
	copy.unpack(old)
	_expect(copy.gear.is_empty() and copy.pile.cash == 40, "a save from before gear still works")
	var cast: Array[String] = ["june", "", "hank"]
	_expect(GearTrade.by_seat(shop, cast) == {"driver": "vacuum", "passenger_2": "bat"}, "it goes where they sit")
	_expect(GearTrade.is_for_someone_else(["buy_gear", "bat", "hank"], "june"), "a friend can't fill your slot")
	_expect(not GearTrade.is_for_someone_else(["sell_gear", "june"], "june"), "only their own")


func _check_shop() -> void:
	var corner := _shop()._gear_corner
	var hud: float = _shop()._stand.position.distance_to(corner.stand.position)
	_expect(hud > 2.0 * ShopStand.REACH, "the two shops are apart")
	if _shots:
		await _look(Vector3(-2.2, 0, 1.6), GearCorner.PLACE + Vector3(0, 0.2, 0))
		await _shoot("stand")
	await _look(Vector3(-3.6, 0, 2.9), GearCorner.PLACE)
	await _key(KEY_E)
	_expect(corner.panel.is_open() and not _shop()._panel.is_open(), "E opens the gear shop")
	_expect(not _shop()._builder.has_control, "which needs the pointer")
	await _shoot("shop")
	_expect(_card("bat").button.text.begins_with("Buy") and _card("air_horn").gear == "air_horn", "it has things to sell")
	await _click_on(_card("bat").button)
	_expect(_game.duel.shop.gear == {"hank": "bat"} and _game.duel.shop.pile.cash == 110, "a click buys it")
	_expect(corner.stand.keeper.pose.is_busy(), "the shopkeeper is happy about it")
	for lines: AudioStreamRandomizer in corner.stand.keeper._lines.values():
		_expect(range(3).all(func(i: int) -> bool: return lines.get_stream(i) != null), "with three things to say")
	_expect(not _shop()._stand.keeper.pose.is_busy(), "but not the one next door")
	await _film("gear_buy")
	_expect(_card("vacuum").button.disabled and "Sell yours" in _card("vacuum").button.text, "then you can't have another")
	await _shoot("bought")
	await _click_on(_card("bat").button)
	_expect(_game.duel.shop.gear.is_empty() and _game.duel.shop.pile.cash == 140, "another click sells it")
	_expect(corner.stand.keeper.pose.is_busy(), "and the shopkeeper reacts to that too")
	await _film("gear_sell")
	await _click_on(_card("bat").button)
	await _key(KEY_O)
	_expect(corner.panel.is_open(), "other keys do nothing in it")
	await _key(KEY_ESCAPE)
	_expect(not corner.panel.is_open() and _shop()._builder.has_control, "Esc leaves")
	_expect(not _game.pause.menu.visible, "without pausing the game")
	var plan := _plan().size()
	await _look(Vector3(2.4, 0, 1.6), Vector3(0, 0.4, 0.3))
	await _shoot("wearing")
	_expect(_plan().size() == plan, "the cart stays the same")


## A few pictures of one act. Waits until it is over.
func _film(title: String) -> void:
	for i in 4:
		await _wait(20)
		await _shoot("%s_%d" % [title, i])
	await _wait(40)
	_expect(not _shop()._gear_corner.stand.keeper.pose.is_busy(), "then it is over")


func _card(gear: String) -> GearCard:
	var cards := _shop()._gear_corner.panel.cards
	return cards[cards.find_custom(func(card: GearCard) -> bool: return card.gear == gear)]
