class_name StarButton
extends Button
## A star that is either on or off. It is drawn, because the letters on the screen have no star.

const SIZE := 40.0
const POINTS := 5

var _is_lit: bool


func _init(is_lit: bool) -> void:
	_is_lit = is_lit
	custom_minimum_size = Vector2(SIZE, SIZE)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tooltip_text = "Take the star off" if is_lit else "Keep this one"


func _draw() -> void:
	var corners := PackedVector2Array()
	for i in POINTS * 2:
		var out := SIZE * (0.34 if i % 2 == 0 else 0.15)
		corners.append(size / 2.0 + Vector2.UP.rotated(i * PI / POINTS) * out)
	if _is_lit:
		draw_colored_polygon(corners, ShopLook.SALE)
	corners.append(corners[0])
	draw_polyline(corners, ShopLook.SALE if _is_lit else ShopLook.CREAM.darkened(0.25), 2.0, true)
