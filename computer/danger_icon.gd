class_name DangerIcon
extends Control
## A red picture of what is dangerous about a rival's cart, for under the word WARNING. Each trick in
## CartBook has a function here with its name. Everything is drawn on a square from 0 to 100.

const RED := Color("ff2a1a")
const SAFE := Color("2fd04a")
const HOLE := Color("000000")

var _trick := ""


func _init(size_on_screen: float) -> void:
	custom_minimum_size = Vector2.ONE * size_on_screen
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## "" is a green check mark, and "none" stays empty.
func show_trick(trick: String) -> void:
	_trick = trick
	queue_redraw()


static func has_picture(trick: String) -> bool:
	var icon := DangerIcon.new(1.0)
	var is_there := icon.has_method("_draw_" + trick)
	icon.free()
	return is_there


func _draw() -> void:
	var middle := (size - Vector2.ONE * minf(size.x, size.y)) / 2.0
	draw_set_transform(middle, 0.0, Vector2.ONE * minf(size.x, size.y) / 100.0)
	call("_draw_" + (_trick if _trick else "nothing"))


func _shape(points: Array, color := RED) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)


func _line(from: Vector2, to: Vector2, thick: float, color := RED) -> void:
	draw_line(from, to, color, thick)


func _draw_nothing() -> void:
	draw_polyline([Vector2(15, 52), Vector2(40, 78), Vector2(86, 24)], SAFE, 15.0)


## Seen from the side, pushing snow.
func _draw_plow() -> void:
	draw_arc(Vector2(-8, 46), 36, -0.75, 1.0, 16, RED, 10)
	_shape([Vector2(8, 72), Vector2(20, 80), Vector2(0, 90)])
	_line(Vector2(28, 62), Vector2(48, 62), 8)
	_shape([Vector2(44, 48), Vector2(56, 48), Vector2(62, 24), Vector2(84, 24), Vector2(84, 42), Vector2(99, 42),
		Vector2(99, 74), Vector2(44, 74)])
	_shape([Vector2(64, 46), Vector2(68, 31), Vector2(77, 31), Vector2(77, 46)], HOLE)
	for x: float in [58.0, 86.0]:
		draw_circle(Vector2(x, 76), 13, HOLE)
		draw_circle(Vector2(x, 76), 10, RED)


func _draw_none() -> void:
	pass


func _draw_spikes() -> void:
	var star := PackedVector2Array()
	for i in 20:
		star.append(Vector2(50, 50) + Vector2.UP.rotated(TAU * i / 20.0) * (47.0 if i % 2 == 0 else 23.0))
	draw_colored_polygon(star, RED)
	draw_circle(Vector2(50, 50), 10, HOLE)


## A pile that is about to fall over.
func _draw_tower() -> void:
	for box: Array in [[Vector2(24, 70), 0.0], [Vector2(28, 45), 0.1], [Vector2(40, 21), 0.28]]:
		var turn := Transform2D(box[1], box[0])
		_shape([turn * Vector2(0, 0), turn * Vector2(30, 0), turn * Vector2(30, 21), turn * Vector2(0, 21)])
	draw_circle(Vector2(62, 12), 9, RED)
	draw_rect(Rect2(10, 92, 64, 6), RED)
	draw_arc(Vector2(48, 62), 42, -0.75, 0.35, 12, RED, 6)
	_shape([Vector2(78, 76), Vector2(98, 76), Vector2(85, 92)])


func _draw_saws() -> void:
	var teeth := PackedVector2Array()
	for i in 14:
		teeth.append(Vector2(50, 50) + Vector2.UP.rotated(TAU * i / 14.0) * 47.0)
		teeth.append(Vector2(50, 50) + Vector2.UP.rotated(TAU * (i + 0.25) / 14.0) * 34.0)
	draw_colored_polygon(teeth, RED)
	draw_arc(Vector2(50, 50), 21, 0, TAU, 24, HOLE, 4)
	draw_circle(Vector2(50, 50), 8, HOLE)


func _draw_rocket() -> void:
	draw_set_transform_matrix(get_icon_turn(0.75))
	_shape([Vector2(50, 2), Vector2(63, 20), Vector2(65, 60), Vector2(35, 60), Vector2(37, 20)])
	_shape([Vector2(35, 42), Vector2(35, 66), Vector2(18, 74), Vector2(20, 58)])
	_shape([Vector2(65, 42), Vector2(65, 66), Vector2(82, 74), Vector2(80, 58)])
	_shape([Vector2(38, 65), Vector2(62, 65), Vector2(58, 82), Vector2(50, 99), Vector2(42, 82)])
	draw_circle(Vector2(50, 28), 7, HOLE)


## The same square, turned around its middle.
func get_icon_turn(angle: float) -> Transform2D:
	var big := minf(size.x, size.y) / 100.0
	return Transform2D(angle, size / 2.0).scaled_local(Vector2.ONE * big).translated_local(Vector2(-50, -50))


func _draw_cannon() -> void:
	var turn := Transform2D(-0.4, Vector2(38, 56))
	_shape([turn * Vector2(-26, -14), turn * Vector2(40, -10), turn * Vector2(40, -14), turn * Vector2(47, -14),
		turn * Vector2(47, 14), turn * Vector2(40, 14), turn * Vector2(40, 10), turn * Vector2(-26, 14)])
	draw_circle(turn * Vector2(-30, 0), 6, RED)
	draw_circle(Vector2(38, 70), 21, HOLE)
	draw_circle(Vector2(38, 70), 18, RED)
	draw_circle(Vector2(38, 70), 6, HOLE)
	draw_circle(Vector2(91, 20), 9, RED)


func _draw_scoop() -> void:
	_shape([Vector2(8, 52), Vector2(8, 92), Vector2(62, 92), Vector2(76, 78), Vector2(76, 52), Vector2(64, 52),
		Vector2(64, 72), Vector2(56, 80), Vector2(20, 80), Vector2(20, 52)])
	_line(Vector2(72, 70), Vector2(98, 70), 9)
	_line(Vector2(42, 70), Vector2(42, 30), 11)
	_shape([Vector2(22, 34), Vector2(62, 34), Vector2(42, 6)])


func _draw_harpoon() -> void:
	_line(Vector2(28, 72), Vector2(80, 20), 8)
	_shape([Vector2(97, 3), Vector2(90, 42), Vector2(77, 24), Vector2(58, 10)])
	var rope := PackedVector2Array()
	for i in 17:
		rope.append(Vector2(28 - i * 1.3, 72 + i * 1.3) + Vector2(1, 1) * sin(i * 0.8) * 9.0)
	draw_polyline(rope, RED, 5)


## The wooden arm on its way down.
func _draw_arm() -> void:
	_shape([Vector2(4, 92), Vector2(44, 92), Vector2(36, 66), Vector2(12, 66)])
	_line(Vector2(24, 72), Vector2(66, 34), 10)
	draw_circle(Vector2(72, 29), 14, RED)
	draw_arc(Vector2(24, 72), 68, -0.35, 0.2, 10, RED, 6)
	_shape([Vector2(78, 82), Vector2(99, 84), Vector2(87, 98)])


func _draw_weight() -> void:
	draw_arc(Vector2(50, 20), 13, 0, TAU, 20, RED, 7)
	_shape([Vector2(28, 34), Vector2(72, 34), Vector2(94, 92), Vector2(6, 92)])
	# It says 10.
	_line(Vector2(37, 48), Vector2(37, 80), 7, HOLE)
	draw_arc(Vector2(58, 64), 12, 0, TAU, 20, HOLE, 7)


## The Little Guy has something over their head.
func _draw_roof() -> void:
	_shape([Vector2(50, 6), Vector2(98, 44), Vector2(88, 54), Vector2(50, 24), Vector2(12, 54), Vector2(2, 44)])
	draw_circle(Vector2(50, 54), 11, RED)
	_shape([Vector2(36, 68), Vector2(64, 68), Vector2(68, 94), Vector2(32, 94)])


## A skull, for a boss.
func _draw_boss() -> void:
	draw_circle(Vector2(50, 40), 36, RED)
	draw_rect(Rect2(30, 64, 40, 28), RED)
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(50 + side * 15, 42), 10, HOLE)
		_line(Vector2(50 + side * 7, 78), Vector2(50 + side * 7, 92), 3, HOLE)
	_shape([Vector2(50, 54), Vector2(44, 66), Vector2(56, 66)], HOLE)
