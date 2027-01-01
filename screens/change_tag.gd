class_name ChangeTag
extends Label
## Hangs under a number and says how much it just changed, such as "+9". It adds up what comes in
## quick succession, and fades away by itself.

const TIME := 1.8
const FADE := 0.5

var _sum := 0
var _left := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_font_override("font", SignLook.title_font())
	add_theme_font_size_override("font_size", 22)
	add_theme_color_override("font_outline_color", SignLook.DARK)
	add_theme_constant_override("outline_size", 7)
	position = Vector2(-8, 36)
	visible = false


func add(change: int) -> void:
	_sum = change + (_sum if visible else 0)
	text = "%+d" % _sum
	add_theme_color_override("font_color", ShopLook.FOR_CASH if _sum > 0 else Color("ff8f7a"))
	_left = TIME
	visible = _sum != 0


func _process(delta: float) -> void:
	_left -= delta
	modulate.a = clampf(_left / FADE, 0.0, 1.0)
	visible = visible and _left > 0.0
