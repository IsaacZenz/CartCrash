class_name ShopAwning
extends Control
## The striped roof along the top of the shop menu, with the name of the shop on a board.

const HEIGHT := 58.0
const STRIPES := 26


func _init() -> void:
	custom_minimum_size.y = HEIGHT
	var board := PanelContainer.new()
	board.add_theme_stylebox_override("panel", ShopLook.box(ShopLook.WOOD, 6, ShopLook.DARK, 3))
	board.add_child(Words.make(26, "  SCRAP SHOP  "))
	board.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	board.grow_horizontal = Control.GROW_DIRECTION_BOTH
	board.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(board)


func _draw() -> void:
	var wide := size.x / STRIPES
	var straight := HEIGHT - wide / 2.0
	for i in STRIPES:
		var color := ShopLook.RED if i % 2 == 0 else ShopLook.CREAM
		draw_circle(Vector2((i + 0.5) * wide, straight), wide / 2.0, color.darkened(0.12))
		draw_rect(Rect2(i * wide, 0, wide, straight), color)
	draw_rect(Rect2(0, 0, size.x, 6), Color(0, 0, 0, 0.18))
