class_name SignTest
extends PretendBuilder
## Checks that the signs on the screen don't pile up, and that your cart's sign opens and closes.
## godot --headless --fixed-fps 60 -- --signs


static func from_command_line(game: Node) -> SignTest:
	return SignTest.new(game) if "--signs" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	_game.open_build()
	await _wait(10)
	await _check_signs()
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
