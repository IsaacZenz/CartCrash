class_name OnlinePanel
extends CanvasLayer
## The box for playing with a friend. O opens and closes it.

signal host_pressed
signal join_pressed(address: String)
signal leave_pressed
signal switched(is_open: bool)

const LAST_ADDRESS := "user://last_address.txt"

var _box := PanelContainer.new()
var _news := _words("", 20)
var _address := LineEdit.new()
var _host := _button("Host a game", func() -> void: host_pressed.emit())
var _join := _button("Join", _on_join)
var _leave := _button("Stop playing together", func() -> void: leave_pressed.emit())


func _ready() -> void:
	layer = 2
	_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_box.grow_vertical = Control.GROW_DIRECTION_BOTH
	_box.custom_minimum_size = Vector2(560, 0)
	_box.visible = false
	_box.visibility_changed.connect(func() -> void: switched.emit(_box.visible))
	add_child(_box)
	var edge := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		edge.add_theme_constant_override("margin_" + side, 24)
	_box.add_child(edge)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 14)
	edge.add_child(rows)
	_address.placeholder_text = "The host's address, like 192.168.1.20"
	_address.text = FileAccess.get_file_as_string(LAST_ADDRESS) if FileAccess.file_exists(LAST_ADDRESS) else ""
	_address.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_address.text_submitted.connect(func(_text: String) -> void: _on_join())
	var joining := HBoxContainer.new()
	joining.add_child(_address)
	joining.add_child(_join)
	for row: Control in [_words("Play with a friend", 30), _host, joining, _leave, _news, _words("O or Esc: close", 16)]:
		rows.add_child(row)


func toggle() -> void:
	_box.visible = not _box.visible
	if _box.visible:
		_host.grab_focus()


func close() -> void:
	_box.visible = false


func say(words: String) -> void:
	_news.text = words
	_box.visible = true


## While the box is open, keys are for it and not for the game.
func _input(event: InputEvent) -> void:
	if _box.visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void:
	if _box.visible:
		if event.is_pressed() and event.physical_keycode == KEY_O:
			close()
		get_viewport().set_input_as_handled()


func _on_join() -> void:
	var address := _address.text.strip_edges()
	if address:
		var file := FileAccess.open(LAST_ADDRESS, FileAccess.WRITE)
		if file:
			file.store_string(address)
		join_pressed.emit(address)


func _words(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	return label


func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", 22)
	button.pressed.connect(action)
	return button
