class_name SignTest
extends PretendBuilder
## Checks that the signs on the screen don't pile up, that your cart's sign opens and closes, that
## hints go once you know the key, that changes show, and that the text can be bigger.
## godot --headless --fixed-fps 60 -- --signs


static func from_command_line(game: Node) -> SignTest:
	return SignTest.new(game) if "--signs" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	_game.open_build()
	await _wait(10)
	await _check_signs()
	await _check_known_keys()
	await _check_changes()
	await _check_text_size()
	_finish("SIGNS")


func _check_signs() -> void:
	var hud := _shop()._hud
	_expect(not hud._card._body.visible, "your cart is only an icon at first")
	await _key(KEY_F)
	_expect(hud._card._body.visible, "F opens it")
	await _key(KEY_F)
	_expect(not hud._card._body.visible, "and closes it")
	hud.tell("One")
	_shop()._corner._card.think()
	_expect(not hud._news.visible and _shop()._corner._card._paper.visible, "a new message takes the place of the old one")
	_shop()._corner._card.clear()


func _check_known_keys() -> void:
	var slip := KeyHints.new()
	_shop()._hud.add_child(slip)
	KnownKeys.is_on = true
	for i in KnownKeys.TIMES.swing:
		slip.say("Right click: pick up the plank     Left click: swing the gear")
		_expect("swing" in slip._shown, "the hint is still there after %d swings" % i)
		await _click(MOUSE_BUTTON_LEFT)
	slip.say("Right click: pick up the plank     Left click: swing the bone")
	_expect(slip._shown == "Right click: pick up the plank", "then you know how to swing: " + slip._shown)
	slip.say("Left click: swing the bone")
	_expect(not slip.visible, "and a slip without hints goes away")
	KnownKeys.is_on = false
	KnownKeys._used = {}
	DirAccess.remove_absolute(KnownKeys.PATH)
	slip.queue_free()


func _check_changes() -> void:
	var pile := PileRow.new()
	_shop()._hud.add_child(pile)
	pile.start_at({"wood": 5})
	_expect(not pile._tags.wood.visible, "nothing changed at first")
	pile.show_pile({"wood": 7})
	pile.show_pile({"wood": 10})
	_expect(pile._tags.wood.text == "+5", "what comes in adds up: " + pile._tags.wood.text)
	await _wait(roundi(ChangeTag.TIME * 60) + 10)
	_expect(not pile._tags.wood.visible, "and goes away")
	pile.queue_free()


func _check_text_size() -> void:
	var hud := _shop()._hud
	var card := hud._card
	var before := card.get_global_rect()
	SignRoot.chosen = "Extra large"
	await _wait(3)
	var after := card.get_global_rect()
	_expect(after.size.y > before.size.y * 1.2, "the text gets bigger")
	_expect(get_viewport().get_visible_rect().encloses(after), "and stays on the screen")
	await _key(KEY_F)
	_shop()._on_part_picked("fridge")
	await _wait(6)
	var held := hud._slip.get_global_rect()
	_expect(not card.get_global_rect().intersects(held), "what you hold stays clear of your cart's sign")
	_hands().put_back()
	await _key(KEY_F)
	SignRoot.chosen = "Normal"
