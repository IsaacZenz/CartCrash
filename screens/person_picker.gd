class_name PersonPicker
extends CanvasLayer
## Where you choose who to be, by going through everyone in Crew.PLAYABLE.

signal picked(person: String)
signal back_pressed

var _casting: Casting
var _people := Crew.PLAYABLE.keys()
var _number := 0
var _stage := PersonStage.new()
var _name := Words.make(52)
var _about := Words.make(24)
var _pick := Words.button("", _on_pick, 30)
var _news := Words.make(20)


func _init(casting: Casting) -> void:
	_casting = casting
	casting.changed.connect(_describe)
	layer = 3
	visible = false
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.offset_top = 80
	_stage.offset_bottom = -190
	var wall := ColorRect.new()
	wall.color = PersonStage.WALL
	wall.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(wall)
	root.add_child(_stage)
	Words.put(root, Words.make(34, "Who are you?"), 0.0, 24, 74)
	Words.put(root, _name, 1.0, -212, -146)
	Words.put(root, _about, 1.0, -144, -110)
	Words.put(root, _news, 1.0, -36, -8)
	_add_arrow(root, "<", -1, -300)
	_add_arrow(root, ">", 1, 230)
	_pick.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_pick.offset_left = -150
	_pick.offset_right = 150
	_pick.offset_top = -100
	_pick.offset_bottom = -46
	root.add_child(_pick)
	var back := Words.button("Back", func() -> void: back_pressed.emit())
	back.position = Vector2(24, 24)
	back.focus_mode = Control.FOCUS_NONE
	root.add_child(back)


## Starts at the person you have now.
func open() -> void:
	visible = true
	_news.text = ""
	_show(_people.find(_casting.my_person()))


## A line at the bottom, such as the address that friends have to type.
func say(words: String) -> void:
	_news.text = words


func _add_arrow(root: Control, text: String, step: int, left: int) -> void:
	var arrow := Words.button(text, func() -> void: _show(_number + step), 44)
	arrow.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	arrow.offset_left = left
	arrow.offset_right = left + 70
	arrow.offset_top = -90
	arrow.offset_bottom = 0
	arrow.focus_mode = Control.FOCUS_NONE
	root.add_child(arrow)


func _show(number: int) -> void:
	_number = posmod(number, _people.size())
	_stage.show_person(_people[_number])
	_describe()


## Someone else may take a person while you look at them.
func _describe() -> void:
	if not visible:
		return
	var person: String = _people[_number]
	var taker := _casting.taken_by(person)
	_name.text = person.capitalize()
	_about.text = Crew.PLAYABLE[person]
	_pick.disabled = taker != ""
	_pick.text = "Taken by " + taker if taker else "Be " + person.capitalize()
	if not taker:
		_pick.grab_focus()


func _on_pick() -> void:
	picked.emit(_people[_number])


func _input(event: InputEvent) -> void:
	if not visible or event is not InputEventKey or not event.pressed:
		return
	match event.physical_keycode:
		KEY_LEFT, KEY_A:
			_show(_number - 1)
		KEY_RIGHT, KEY_D:
			_show(_number + 1)
		KEY_ESCAPE:
			back_pressed.emit()
		_:
			return
	get_viewport().set_input_as_handled()


## The game behind the screen doesn't get any keys but F11.
func _shortcut_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.physical_keycode != KEY_F11:
		get_viewport().set_input_as_handled()
