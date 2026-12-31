class_name StartMenu
extends CanvasLayer
## The first thing you see. Your cart and the rival's go around behind it.

signal game_chosen(slot: SaveSlot, is_new: bool)
signal join_pressed(address: String)
signal quit_pressed

const WIDTH := 400
const SHADE := Color(0.07, 0.09, 0.12, 0.72)

var _news := Words.make(20)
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
	var shade := ColorRect.new()
	shade.color = SHADE
	shade.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	shade.offset_right = WIDTH + 120
	root.add_child(shade)
	var rows := VBoxContainer.new()
	rows.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	rows.offset_left = 60
	rows.offset_right = 60 + WIDTH
	rows.alignment = BoxContainer.ALIGNMENT_CENTER
	rows.add_theme_constant_override("separation", 14)
	root.add_child(rows)
	_address.visible = false
	_address.join_pressed.connect(func(address: String) -> void: join_pressed.emit(address))
	_news.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_news.custom_minimum_size.y = 90
	var host := Words.button("Host a game", _open_saves.bind(SaveSlot.HOSTED), 28)
	var join := Words.button("Join a game", _show_address, 28)
	var leave := Words.button("Quit", func() -> void: quit_pressed.emit(), 28)
	_first.add_theme_constant_override("separation", 14)
	for row: Control in [_play, host, join, _address, leave]:
		_first.add_child(row)
	_saves.closed.connect(_show_first)
	_saves.chosen.connect(func(slot: SaveSlot, is_new: bool) -> void: game_chosen.emit(slot, is_new))
	for row: Control in [Words.make(68, "Cart Crash"), _first, _saves, _news]:
		rows.add_child(row)
	var version := Words.make(16, "Version " + ProjectSettings.get_setting("application/config/version"))
	Words.put(root, version, 1.0, -36, -12)
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func open() -> void:
	visible = true
	_news.text = ""
	_show_first()


func say(words: String) -> void:
	_news.text = words


func _show_first() -> void:
	_saves.visible = false
	_address.visible = false
	_first.visible = true
	_play.grab_focus()


func _open_saves(kind: String) -> void:
	_first.visible = false
	_saves.open(SaveSlot.new(kind))


func _show_address() -> void:
	_address.visible = true
	_address.focus()


## The game behind the menu doesn't get any keys but F11.
func _shortcut_input(event: InputEvent) -> void:
	if not visible or event is not InputEventKey or event.physical_keycode == KEY_F11:
		return
	get_viewport().set_input_as_handled()
	if event.physical_keycode == KEY_ESCAPE and event.pressed and not event.is_echo() and _saves.visible:
		_saves.go_back()
