class_name StartMenu
extends CanvasLayer
## The first thing you see. Your cart and the rival's go around behind it.

signal play_pressed
signal host_pressed
signal join_pressed(address: String)
signal quit_pressed

const WIDTH := 400
const SHADE := Color(0.07, 0.09, 0.12, 0.72)

var _news := Words.make(20)
var _address := AddressBox.new()
var _play := Words.button("Play alone", func() -> void: play_pressed.emit(), 28)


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
	var host := Words.button("Host a game", func() -> void: host_pressed.emit(), 28)
	var join := Words.button("Join a game", _show_address, 28)
	var leave := Words.button("Quit", func() -> void: quit_pressed.emit(), 28)
	for row: Control in [Words.make(68, "Cart Crash"), _play, host, join, _address, leave, _news]:
		rows.add_child(row)
	var version := Words.make(16, "Version " + ProjectSettings.get_setting("application/config/version"))
	Words.put(root, version, 1.0, -36, -12)
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func open() -> void:
	visible = true
	_address.visible = false
	_news.text = ""
	_play.grab_focus()


func say(words: String) -> void:
	_news.text = words


func _show_address() -> void:
	_address.visible = true
	_address.focus()


## The game behind the menu doesn't get any keys but F11.
func _shortcut_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.physical_keycode != KEY_F11:
		get_viewport().set_input_as_handled()
