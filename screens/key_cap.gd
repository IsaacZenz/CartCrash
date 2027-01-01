class_name KeyCap
extends Control
## A little picture of a key on the keyboard, or of the mouse with the button to use in red.

const TALL := 28.0
const MOUSE := ["Left click", "Right click", "Scroll", "Mouse", "Wheel"]

var _name: String


func _init(name_shown: String) -> void:
	_name = name_shown
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if _name in MOUSE:
		custom_minimum_size = Vector2(22, TALL)
		return
	var label := SignLook.title(15, SignLook.INK, _name)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.offset_bottom = -4
	add_child(label)
	custom_minimum_size = Vector2(maxf(TALL, label.get_minimum_size().x + 16.0), TALL)


func _draw() -> void:
	if _name in MOUSE:
		_draw_mouse()
		return
	var face := StyleBoxFlat.new()
	face.bg_color = Color.WHITE
	face.border_color = SignLook.FAINT
	face.set_border_width_all(1)
	face.border_width_bottom = 4
	face.set_corner_radius_all(6)
	draw_style_box(face, Rect2(Vector2.ZERO, size))


func _draw_mouse() -> void:
	var body := StyleBoxFlat.new()
	body.bg_color = Color.WHITE
	body.border_color = SignLook.INK
	body.set_border_width_all(2)
	body.set_corner_radius_all(11)
	body.corner_radius_top_left = 9
	body.corner_radius_top_right = 9
	var middle := size.x / 2.0
	draw_style_box(body, Rect2(Vector2.ZERO, size))
	if _name in ["Left click", "Right click"]:
		var button := StyleBoxFlat.new()
		button.bg_color = SignLook.BAD
		var is_left := _name == "Left click"
		button.corner_radius_top_left = 7 if is_left else 0
		button.corner_radius_top_right = 0 if is_left else 7
		draw_style_box(button, Rect2(2 if is_left else middle, 2, middle - 2, 10))
	draw_line(Vector2(2, 12), Vector2(size.x - 2, 12), SignLook.INK, 1.5)
	draw_line(Vector2(middle, 2), Vector2(middle, 12), SignLook.INK, 1.5)
	if _name in ["Scroll", "Wheel"]:
		draw_line(Vector2(middle, 4), Vector2(middle, 11), SignLook.BAD, 4.5)
