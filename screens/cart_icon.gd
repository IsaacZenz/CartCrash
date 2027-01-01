class_name CartIcon
extends Control
## A little drawing of a cart.

const SIZE := Vector2(38, 28)

var _color := SignLook.INK


func _init() -> void:
	custom_minimum_size = SIZE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_color(color: Color) -> void:
	_color = color
	queue_redraw()


func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(1, 5), Vector2(37, 5), Vector2(33, 18), Vector2(5, 18)]), _color)
	for x: float in [11.0, 27.0]:
		draw_circle(Vector2(x, 21), 6.5, _color, true, -1.0, true)
		draw_circle(Vector2(x, 21), 2.4, SignLook.PAPER, true, -1.0, true)
