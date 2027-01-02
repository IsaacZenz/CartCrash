class_name SharedShopTest
extends OutfitTest
## Checks between two copies of the game that both can have the shop open, buy and sell at the same time,
## and that nobody spends what someone else just spent. tools/check.sh starts both.
## The host gets --shopping-host=24720, the friend gets --shopping-join=127.0.0.1:24720

const LAST := "barrel"
## The first step of another branch.
const ALSO := "crate"


static func from_command_line(game: Node) -> SharedShopTest:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shopping-"):
			return SharedShopTest.new(game)
	return null


func _init(game: Node) -> void:
	super(game)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shopping-join="):
			_address = arg.get_slice("=", 1)
			_is_friend = true
		elif arg.begins_with("--shopping-host="):
			_game.online.connection.port = int(arg.get_slice("=", 1))


func _ready() -> void:
	await _wait(30)
	if _is_friend:
		await _be_friend()
	else:
		await _be_host()
	_finish("SHOPPING")


func _be_host() -> void:
	_game.online.host()
	_shop().unlocked[LAST] = true
	_shop().pile = {"cash": 400, "wood": 50, "metal": 50}
	_game.open_build()
	await _until(func() -> bool: return FRIEND_PLAYS in _game.duel.cast, "a friend joins")
	await _open_shop()
	# The friend has it open too now, and unlocks something.
	await _until(func() -> bool: return _shop().is_unlocked("bicycle_wheel"), "the friend unlocks something")
	_expect(_panel().is_open(), "while the host's shop stays open")
	var button := _button("bicycle_wheel")
	await _until(func() -> bool: return not button.disabled, "and the host sees it there right away")
	_game.build.workshop.edit_wanted.emit(["unlock", ALSO])
	await _until(_has_sold, "the friend sells something while the host is shopping")
	_panel().close()
	# Exactly enough for one more.
	_shop().pile = _shop().price(LAST).duplicate()
	_game.build._on_changed(Teams.BLUE)
	await _until(func() -> bool: return _count(LAST) > 0, "the friend spends the last of it")
	await get_tree().create_timer(1.0).timeout
	_expect(_count(LAST) == 1, "but only once")
	_expect(_shop().pile.values().min() >= 0, "and the team never owes anything")
	await _until(func() -> bool: return _game.online.connection.friends().is_empty(), "the friend leaves")


func _be_friend() -> void:
	await get_tree().create_timer(2.0).timeout
	_game.online.joined.connect(func() -> void: _game.door.pick(FRIEND_PLAYS))
	_game.online.join(_address)
	await _until(func() -> bool: return _game.build.is_open() and FRIEND_PLAYS in Crew.cast, "building starts")
	await get_tree().create_timer(1.0).timeout
	await _open_shop()
	_button("bicycle_wheel").pressed.emit()
	await _until(func() -> bool: return _shop().is_unlocked("bicycle_wheel"), "the friend can unlock")
	await _until(func() -> bool: return _shop().is_unlocked(ALSO), "and sees what the host unlocks")
	_expect(_panel().is_open(), "with the shop still open")
	_panel().close()
	var wall := _plan()[PlanTree.find_type(_plan(), "low_board")].id
	_game.build.workshop.edit_wanted.emit(["sell", wall])
	await _until(func() -> bool: return PlanTree.find_id(_plan(), wall) < 0, "and can sell")
	await _until(func() -> bool: return _shop().pile == _shop().price(LAST), "there is enough for one more")
	await _spend_twice()
	await get_tree().create_timer(1.0).timeout
	_game.online.leave()


## As if two people stuck one on at the same moment.
func _spend_twice() -> void:
	var hands: Hands = _game.build.workshop._hands
	hands.take_new(LAST)
	for x: float in [0.6, -0.6]:
		_game.build.workshop.edit_wanted.emit(["add", LAST, Vector3(x, 0.7, -0.9), Vector3.ZERO, _plan()[0].id])
	await _until(func() -> bool: return _news() == TooLate.PAID, "the second time you hear why not")
	_expect(hands.held.is_empty(), "and your hands are empty, because nobody can pay for another")


func _open_shop() -> void:
	var builder: Builder = _game.build.workshop._builder
	builder.position = Workshop.STAND * 0.75
	builder.take_control()
	await _wait(3)
	await _key(KEY_E)
	_expect(_panel().is_open(), "E opens the shop right away")


func _has_sold() -> bool:
	return Deals.count(_shop(), Deals.KINDS["sell"]) > 0


func _shop() -> Shop:
	return _game.duel.shop


func _panel() -> ShopPanel:
	return _game.build.workshop._panel


func _button(type: String) -> PartButton:
	for branch in _panel()._branches:
		if branch.button_of(type):
			return branch.button_of(type)
	return null


func _news() -> String:
	return _game.build.workshop._hud._news._words.text if _game.build.is_open() else ""


func _plan() -> Array[PlannedPart]:
	return _game.build.workshop.plan


func _count(type: String) -> int:
	return _plan().filter(func(part: PlannedPart) -> bool: return part.type == type).size()
