class_name KeyMatch
## Whether someone just pressed the key that a hint names.

const BUTTONS := {
	"Left click": [MOUSE_BUTTON_LEFT], "Right click": [MOUSE_BUTTON_RIGHT],
	"Scroll": [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN],
}


static func is_press(event: InputEvent, key: String) -> bool:
	if not event.is_pressed() or event.is_echo():
		return false
	if event is InputEventMouseButton:
		return event.button_index in BUTTONS.get(key, [])
	return event is InputEventKey and OS.get_keycode_string(event.physical_keycode) == key
