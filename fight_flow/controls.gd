class_name Controls
extends Node
## Turns key presses into what the player wants. Steering is in KeyboardPilot.

signal go
signal start_over
signal cart_picked(index: int)
signal rival_rule_switched
signal view_switched
signal online_pressed


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.is_echo():
		return
	match event.physical_keycode:
		KEY_SPACE, KEY_ENTER:
			go.emit()
		KEY_R:
			start_over.emit()
		KEY_1, KEY_2, KEY_3:
			cart_picked.emit(event.physical_keycode - KEY_1)
		KEY_K:
			rival_rule_switched.emit()
		KEY_V:
			view_switched.emit()
		KEY_O:
			online_pressed.emit()
		KEY_F11:
			_switch_full_screen()
		KEY_ESCAPE:
			get_tree().quit()


func _switch_full_screen() -> void:
	var is_full := get_window().mode == Window.MODE_FULLSCREEN
	get_window().mode = Window.MODE_WINDOWED if is_full else Window.MODE_FULLSCREEN
