class_name Controls
extends Node
## Turns key presses into what the player wants. Steering is in KeyboardPilot.

signal go
## Enter, for heading back early.
signal enough
signal start_over
signal build
signal rival_rule_switched
signal skip_place
signal view_switched
signal online_pressed
signal pause_pressed
signal replay_pressed


func _init() -> void:
	# F11 also works while the game is paused. The pause menu keeps the other keys.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.is_echo():
		return
	match event.physical_keycode:
		KEY_SPACE:
			go.emit()
		KEY_ENTER, KEY_KP_ENTER:
			enough.emit()
			go.emit()
		KEY_R:
			start_over.emit()
		KEY_B:
			build.emit()
		KEY_K:
			rival_rule_switched.emit()
		KEY_N:
			skip_place.emit()
		KEY_V:
			view_switched.emit()
		KEY_O:
			online_pressed.emit()
		KEY_T:
			replay_pressed.emit()
		KEY_F11:
			_switch_full_screen()
		KEY_ESCAPE:
			pause_pressed.emit()


func _switch_full_screen() -> void:
	var is_full := get_window().mode == Window.MODE_FULLSCREEN
	get_window().mode = Window.MODE_WINDOWED if is_full else Window.MODE_FULLSCREEN
