class_name SaleBurst
extends Control
## A loud paper star that wiggles and says there is something cheap.

const POINTS := 14
const SPEED := 2.4
const SWING := 0.09

var _age := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(136, 96)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()


func _draw() -> void:
	draw_set_transform(size / 2.0, sin(_age * SPEED) * SWING - 0.12)
	_draw_star(1.0, ShopLook.CREAM)
	_draw_star(0.88, ShopLook.RED)
	var font := get_theme_default_font()
	_write(font, "SPECIAL", -4.0, 19)
	_write(font, "BUY!", 20.0, 25)


func _draw_star(share: float, color: Color) -> void:
	var corners := PackedVector2Array()
	for i in POINTS * 2:
		var reach := share if i % 2 == 0 else share * 0.78
		corners.append(Vector2.from_angle(PI * i / POINTS) * reach * Vector2(74, 52))
	draw_colored_polygon(corners, color)


func _write(font: Font, words: String, y: float, height: int) -> void:
	var at := Vector2(-60, y)
	draw_string_outline(font, at, words, HORIZONTAL_ALIGNMENT_CENTER, 120, height, 6, ShopLook.DARK)
	draw_string(font, at, words, HORIZONTAL_ALIGNMENT_CENTER, 120, height, ShopLook.SALE)
