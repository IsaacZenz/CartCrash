class_name AddressBox
extends HBoxContainer
## Where you paste the code of a friend's game, or type its address at home. It remembers the last
## address, but no codes, because those are new every time.

signal join_pressed(address: String)

const LAST_ADDRESS := "user://last_address.txt"

var _address := LineEdit.new()


func _init() -> void:
	_address.placeholder_text = "Paste your friend's code"
	_address.text = FileAccess.get_file_as_string(LAST_ADDRESS) if FileAccess.file_exists(LAST_ADDRESS) else ""
	_address.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_address.text_submitted.connect(func(_text: String) -> void: _on_join())
	add_child(_address)
	add_child(Words.button("Join", _on_join))


func focus() -> void:
	look_for_code()
	_address.grab_focus()
	_address.select_all()


## Someone who just copied a code only has to press Join.
func look_for_code() -> void:
	var copied := DisplayServer.clipboard_get().strip_edges()
	if Lines.is_code(copied):
		_address.text = copied


func _on_join() -> void:
	var address := _address.text.strip_edges()
	if address:
		var file := null if Lines.is_code(address) else FileAccess.open(LAST_ADDRESS, FileAccess.WRITE)
		if file:
			file.store_string(address)
		join_pressed.emit(address)
