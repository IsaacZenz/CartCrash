class_name AddressBox
extends HBoxContainer
## Where you paste the code of a friend's game, or type its address at home. It starts empty, because
## codes are new every time and an old address only leads nowhere.

signal join_pressed(address: String)

var _address := LineEdit.new()


func _init() -> void:
	_address.placeholder_text = "Paste your friend's code"
	_address.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_address.text_submitted.connect(func(_text: String) -> void: _on_join())
	_address.text_changed.connect(_on_typed)
	add_child(_address)
	add_child(Words.button("Join", _on_join))


func focus() -> void:
	look_for_code()
	_address.grab_focus()
	_address.select_all()


## Someone who just copied a code, or the whole message around it, only has to press Join.
func look_for_code() -> void:
	var code := Lines.find_code(DisplayServer.clipboard_get())
	if code:
		_address.text = code


## Pasting glues lines together, so the code is taken from what was copied.
func _on_typed(text: String) -> void:
	var code := Lines.find_code(DisplayServer.clipboard_get())
	if code and text != code and code in text:
		_address.text = code
		_address.caret_column = code.length()


func _on_join() -> void:
	if _address.text.strip_edges():
		join_pressed.emit(_address.text)
