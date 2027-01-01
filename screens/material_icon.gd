class_name MaterialIcon
extends Control
## A little drawing of one material: a bill, a plank, a gear, a lightning bolt or a bone.

const SIZE := 44.0
const EDGE := Color("26303d")

var _kind: String
var _scale: Vector2


func _init(kind: String, wide := SIZE) -> void:
	_kind = kind
	_scale = Vector2.ONE * wide / 2.0
	custom_minimum_size = Vector2.ONE * wide
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	draw_set_transform(size / 2.0, 0.0, _scale)
	var color: Color = Materials.COLORS[_kind]
	match _kind:
		"cash":
			_draw_bill(color)
		"wood":
			_draw_plank(color)
		"metal":
			_draw_gear(color)
		"electrical":
			_draw_bolt(color)
		"bone":
			_draw_bone(color)


func _draw_bill(color: Color) -> void:
	draw_rect(Rect2(-0.95, -0.5, 1.9, 1.0), color)
	draw_rect(Rect2(-0.8, -0.36, 1.6, 0.72), color.darkened(0.45), false, 0.07)
	draw_circle(Vector2.ZERO, 0.25, color.darkened(0.45))


func _draw_plank(color: Color) -> void:
	draw_set_transform(size / 2.0, -0.5, _scale)
	draw_rect(Rect2(-0.95, -0.34, 1.9, 0.68), color)
	for y in [-0.12, 0.12]:
		draw_line(Vector2(-0.8, y), Vector2(0.75, y), color.darkened(0.35), 0.06)
	for x in [-0.8, 0.8]:
		draw_circle(Vector2(x, 0), 0.07, EDGE)


func _draw_gear(color: Color) -> void:
	for i in 4:
		var way := Vector2.from_angle(PI * i / 4.0) * 0.95
		draw_line(-way, way, color, 0.3)
	draw_circle(Vector2.ZERO, 0.68, color)
	draw_circle(Vector2.ZERO, 0.27, EDGE)


func _draw_bolt(color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(0.2, -0.98), Vector2(-0.6, 0.14), Vector2(-0.08, 0.14),
		Vector2(-0.24, 0.98), Vector2(0.6, -0.2), Vector2(0.08, -0.2)]), color)


func _draw_bone(color: Color) -> void:
	draw_line(Vector2(-0.6, 0.6), Vector2(0.6, -0.6), color, 0.32)
	for spot: Vector2 in [Vector2(-0.8, 0.5), Vector2(-0.5, 0.8), Vector2(0.8, -0.5), Vector2(0.5, -0.8)]:
		draw_circle(spot, 0.25, color)
