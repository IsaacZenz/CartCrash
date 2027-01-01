class_name InviteButton
extends Button
## Copies the code that friends need to join your game. It is only there while you have one.

const TEXT := "Copy the code for your friends"
const DONE := "Copied! Now send it to them"
## Seconds before it says what it does again.
const DONE_TIME := 3.0

var _code := ""


func _init() -> void:
	text = TEXT
	visible = false
	focus_mode = Control.FOCUS_NONE
	add_theme_font_size_override("font_size", 22)
	pressed.connect(_copy)


func offer(code: String) -> void:
	_code = code
	text = TEXT
	visible = code != ""


func _copy() -> void:
	DisplayServer.clipboard_set(_code)
	text = DONE
	await get_tree().create_timer(DONE_TIME).timeout
	text = TEXT
