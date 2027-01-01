class_name ShareBar
extends Control
## A name, a bar that fills up, and the number.

const THICK := 12.0

var _share := 0.0
var _color := SignLook.GOOD
var _number := SignLook.title(17, SignLook.INK)


func _init(name_shown: String) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(250, 38)
	add_child(SignLook.text(16, SignLook.INK, name_shown))
	_number.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_number)


func show_share(share: float, color: Color, number: String) -> void:
	_share = clampf(share, 0.0, 1.0)
	_color = color
	_number.text = number
	queue_redraw()


func _draw() -> void:
	var back := StyleBoxFlat.new()
	back.bg_color = SignLook.PAPER.darkened(0.2)
	back.set_corner_radius_all(6)
	draw_style_box(back, Rect2(0, size.y - THICK, size.x, THICK))
	if _share > 0.0:
		back.bg_color = _color
		draw_style_box(back, Rect2(0, size.y - THICK, maxf(THICK, size.x * _share), THICK))
