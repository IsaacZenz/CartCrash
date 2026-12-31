class_name AddressBox
extends HBoxContainer
## Where you type the address of a friend's game. It remembers the last one.

signal join_pressed(address: String)

const LAST_ADDRESS := "user://last_address.txt"

var _address := LineEdit.new()


func _init() -> void:
	_address.placeholder_text = "The host's address, like 192.168.1.20"
	_address.text = FileAccess.get_file_as_string(LAST_ADDRESS) if FileAccess.file_exists(LAST_ADDRESS) else ""
	_address.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_address.text_submitted.connect(func(_text: String) -> void: _on_join())
	add_child(_address)
	add_child(Words.button("Join", _on_join))


func focus() -> void:
	_address.grab_focus()


func _on_join() -> void:
	var address := _address.text.strip_edges()
	if address:
		var file := FileAccess.open(LAST_ADDRESS, FileAccess.WRITE)
		if file:
			file.store_string(address)
		join_pressed.emit(address)
