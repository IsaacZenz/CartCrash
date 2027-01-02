class_name StartMenu
extends CanvasLayer
## The first thing you see. Your cart and the rival's go around behind it.

signal game_chosen(slot: SaveSlot, is_new: bool)
signal join_pressed(address: String)
## Host a duel against a friend.
signal versus_pressed
signal quit_pressed

const WIDTH := 400

var tapes := TapeList.new()

var _news := Words.on_paper(18)
var _address := AddressBox.new()
var _play := Words.button("Play alone", _open_saves.bind(SaveSlot.SOLO), 28)
## The first page. The other one is about saved games.
var _first := VBoxContainer.new()
var _saves := SaveMenu.new()


func _init() -> void:
	layer = 3
	visible = false
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	root.theme = ShopLook.theme()
	var all := VBoxContainer.new()
	all.custom_minimum_size.x = WIDTH
	all.add_theme_constant_override("separation", 18)
	var sign_board := SignBoard.new(true, 8, -0.025).solid()
	sign_board.add_child(Words.title(76, "Cart Crash", SignLook.PAPER))
	all.add_child(sign_board)
	var page := SignBoard.new(false, 20).solid()
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 14)
	page.add_child(rows)
	all.add_child(page)
	Spots.put(root, all, Control.PRESET_CENTER_LEFT, Vector2(50, 0))
	_address.visible = false
	_address.join_pressed.connect(func(address: String) -> void: join_pressed.emit(address))
	_news.visible = false
	var host := Words.button("Host a game", _open_saves.bind(SaveSlot.HOSTED), 28)
	var versus := Words.button("Versus: battle your friends", func() -> void: versus_pressed.emit(), 28)
	var join := Words.button("Join a game", _show_address, 28)
	var replays := Words.button("Replays", _open_tapes, 28)
	var leave := Words.button("Quit", func() -> void: quit_pressed.emit(), 28)
	var test := Words.button("Test game", _open_saves.bind(SaveSlot.TEST))
	_first.add_theme_constant_override("separation", 14)
	for row: Control in [_play, host, versus, join, _address, replays, test, leave]:
		_first.add_child(row)
	_saves.closed.connect(_show_first)
	tapes.closed.connect(_show_first)
	_saves.chosen.connect(func(slot: SaveSlot, is_new: bool) -> void: game_chosen.emit(slot, is_new))
	for row: Control in [_first, _saves, tapes, _news]:
		rows.add_child(row)
	var version := SignBoard.new(true, 2)
	version.add_child(Words.make(14, "Version " + ProjectSettings.get_setting("application/config/version")))
	Spots.put(root, version, Control.PRESET_BOTTOM_RIGHT)


func open() -> void:
	visible = true
	say("")
	_show_first()


func say(words: String) -> void:
	_news.text = words
	_news.visible = words != ""


func _show_first() -> void:
	_saves.visible = false
	tapes.visible = false
	_address.visible = false
	_first.visible = true
	_play.grab_focus()


func _open_saves(kind: String) -> void:
	_first.visible = false
	_saves.open(SaveSlot.new(kind))


func _open_tapes() -> void:
	say("")
	_first.visible = false
	tapes.open()


func _show_address() -> void:
	_address.visible = true
	_address.focus()


## The game behind the menu doesn't get any keys but F11.
func _shortcut_input(event: InputEvent) -> void:
	if not visible or event is not InputEventKey or event.physical_keycode == KEY_F11:
		return
	get_viewport().set_input_as_handled()
	if event.physical_keycode != KEY_ESCAPE or not event.pressed or event.is_echo():
		return
	if _saves.visible:
		_saves.go_back()
	elif tapes.visible:
		_show_first()
