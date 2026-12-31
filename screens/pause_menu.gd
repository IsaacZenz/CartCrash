class_name PauseMenu
extends CanvasLayer
## The box that Esc opens during a game. PauseSwitch decides whether the game stops.

signal resume_pressed
signal exit_pressed

const SHADE := Color(0.07, 0.09, 0.12, 0.6)

var _about := Words.make(20)
var _resume := Words.button("Resume", func() -> void: resume_pressed.emit(), 28)


func _init() -> void:
	layer = 3
	visible = false
	var shade := ColorRect.new()
	shade.color = SHADE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var rows := VBoxContainer.new()
	rows.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	rows.grow_horizontal = Control.GROW_DIRECTION_BOTH
	rows.grow_vertical = Control.GROW_DIRECTION_BOTH
	rows.custom_minimum_size = Vector2(400, 0)
	rows.add_theme_constant_override("separation", 14)
	add_child(rows)
	var leave := Words.button("Exit to menu", func() -> void: exit_pressed.emit(), 28)
	for row: Control in [Words.make(52, "Pause"), _resume, leave, _about]:
		rows.add_child(row)


func open() -> void:
	visible = true
	_resume.grab_focus()


## A line about what happens to the game meanwhile.
func say(words: String) -> void:
	_about.text = words


## The game behind the menu doesn't get any keys but F11.
func _shortcut_input(event: InputEvent) -> void:
	if not visible or event is not InputEventKey or event.physical_keycode == KEY_F11:
		return
	get_viewport().set_input_as_handled()
	if event.physical_keycode == KEY_ESCAPE and event.pressed and not event.is_echo():
		resume_pressed.emit()
