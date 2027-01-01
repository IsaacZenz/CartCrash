class_name SignBoard
extends PanelContainer
## A sign on the screen. A wooden one has seams and nails, a paper one is plain.

const SEAM := 30.0
const GRAIN := preload("res://textures/wood.jpg")

var _is_wood: bool


func _init(is_wood: bool, margin := 10, tilt := 0.0) -> void:
	_is_wood = is_wood
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pivot_offset_ratio = Vector2(0.5, 0.5)
	rotation = tilt
	var style := StyleBoxFlat.new()
	style.bg_color = SignLook.WOOD if is_wood else SignLook.PAPER
	style.border_color = SignLook.DARK if is_wood else SignLook.PAPER.darkened(0.3)
	style.set_border_width_all(3 if is_wood else 2)
	style.set_corner_radius_all(7 if is_wood else 5)
	style.content_margin_left = margin + (12 if is_wood else 4)
	style.content_margin_right = style.content_margin_left
	style.content_margin_top = margin
	style.content_margin_bottom = margin
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 3)
	add_theme_stylebox_override("panel", style)


func _draw() -> void:
	if not _is_wood:
		return
	var inside := Rect2(Vector2.ONE * 3.0, size - Vector2.ONE * 6.0)
	draw_texture_rect_region(GRAIN, inside, Rect2(Vector2.ZERO, inside.size * 1.5), Color(1, 0.9, 0.8, 0.22))
	var boards := maxi(1, roundi(size.y / SEAM))
	for i in range(1, boards):
		var y := size.y * i / boards
		draw_line(Vector2(3, y), Vector2(size.x - 3, y), Color(SignLook.DARK, 0.55), 1.5, true)
	for x: float in [9.0, size.x - 9.0]:
		for y: float in ([size.y / 2.0] if size.y < 48.0 else [10.0, size.y - 10.0]):
			draw_circle(Vector2(x, y), 2.8, Color("c9c2b4"), true, -1.0, true)
			draw_circle(Vector2(x, y + 0.7), 1.4, Color("8d867a"), true, -1.0, true)
