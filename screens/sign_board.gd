class_name SignBoard
extends PanelContainer
## A sign on the screen. A wooden one has seams and nails, a paper one is plain. The world shows
## through it, but not through the words. Menus are solid().

## How much of the sign you see, from 0 to 1.
const WOOD_SHOWS := 0.5
const PAPER_SHOWS := 0.6
const FIRM_SHOWS := 0.85
const SEAM := 30.0
const GRAIN := preload("res://textures/wood.jpg")

var _is_wood: bool
var _style := StyleBoxFlat.new()


func _init(is_wood: bool, margin := 10, tilt := 0.0) -> void:
	_is_wood = is_wood
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pivot_offset_ratio = Vector2(0.5, 0.5)
	rotation = tilt
	_color_in(WOOD_SHOWS if is_wood else PAPER_SHOWS)
	_style.set_border_width_all(2)
	_style.set_corner_radius_all(7 if is_wood else 5)
	_style.content_margin_left = margin + (12 if is_wood else 4)
	_style.content_margin_right = _style.content_margin_left
	_style.content_margin_top = margin
	_style.content_margin_bottom = margin
	add_theme_stylebox_override("panel", _style)


## For menus, where nothing behind it matters.
func solid() -> SignBoard:
	_color_in(1.0)
	_style.shadow_color = Color(0, 0, 0, 0.35)
	_style.shadow_size = 5
	_style.shadow_offset = Vector2(0, 3)
	return self


## For a short message that has to win from whatever is behind it.
func firm() -> SignBoard:
	_color_in(FIRM_SHOWS)
	return self


## Another color, for when it has to stand out.
func paint(color: Color) -> void:
	_style.bg_color = Color(color, _style.bg_color.a)


func _color_in(shows: float) -> void:
	_style.bg_color = Color(SignLook.WOOD if _is_wood else SignLook.PAPER, shows)
	_style.border_color = Color(SignLook.DARK if _is_wood else SignLook.PAPER.darkened(0.3), shows)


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
