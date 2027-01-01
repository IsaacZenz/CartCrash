class_name PauseMenu
extends CanvasLayer
## The box that Esc opens during a game. PauseSwitch decides whether the game stops.

signal resume_pressed
signal exit_pressed

const SHADE := Color(0.07, 0.09, 0.12, 0.45)

var _about := Words.on_paper(18)
var _size := Words.button("", SignRoot.choose_next, 26)
var _tips := Words.button("", LessonBook.switch, 26)
var _resume := Words.button("Resume", func() -> void: resume_pressed.emit(), 26)


func _init() -> void:
	layer = 3
	visible = false
	var shade := ColorRect.new()
	shade.color = SHADE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var board := SignBoard.new(false, 26).solid()
	board.custom_minimum_size.x = 440
	board.theme = ShopLook.theme()
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 14)
	board.add_child(rows)
	var leave := Words.button("Exit to menu", func() -> void: exit_pressed.emit(), 26)
	_size.pressed.connect(_name_size)
	_tips.pressed.connect(_name_tips)
	_name_size()
	var tip := Words.on_paper(15, "Hold Tab during the game to see all keys")
	for row: Control in [Words.title(46, "Pause"), _resume, _size, _tips, leave, _about, tip]:
		rows.add_child(row)
	var root := Words.layer()
	add_child(root)
	Spots.put(root, board, Control.PRESET_CENTER)


func open() -> void:
	visible = true
	_name_tips()
	_resume.grab_focus()


func _name_size() -> void:
	_size.text = "Text size: " + SignRoot.chosen


func _name_tips() -> void:
	_tips.text = "Tips: " + ("Off" if LessonBook.is_finished() else "On")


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
