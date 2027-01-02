class_name BuildClockSign
extends CanvasLayer
## The time left to build, in the corner of the workshop, and which team is ready.

const HURRY := 20.0

var _time := SignLook.title(34)
var _who := SignLook.text(16, SignLook.PAPER)


func _init() -> void:
	visible = false
	var root := Words.layer()
	add_child(root)
	var board := SignBoard.new(true, 4, 0.01)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 0)
	for label: Label in [_time, _who]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rows.add_child(label)
	board.add_child(rows)
	board.custom_minimum_size.x = 150
	Spots.put(root, board, Control.PRESET_TOP_RIGHT)


func show_time(left: float, ready_teams: Dictionary) -> void:
	var seconds := ceili(left)
	var was := _time.text
	_time.text = "%d:%02d" % [seconds / 60, seconds % 60]
	if left < HURRY and _time.text != was:
		Pop.jump(_time)
	_time.add_theme_color_override("font_color", SignLook.MIDDLING if left < HURRY else SignLook.PAPER)
	if ready_teams.has(Teams.mine):
		_who.text = "You are ready, they aren't yet"
	else:
		_who.text = "They are ready!" if ready_teams else "Pull the lever when ready"
