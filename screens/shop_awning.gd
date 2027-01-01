class_name ShopAwning
extends Control
## The striped roof along the top of the shop menu, with the name of the shop on a board.

const HEIGHT := 58.0
const STRIPES := 26

var _stripes: Array


func _init(title := "SCRAP SHOP", stripes := [ShopLook.RED, ShopLook.CREAM]) -> void:
	_stripes = stripes
	custom_minimum_size.y = HEIGHT
	var board := PanelContainer.new()
	board.add_theme_stylebox_override("panel", ShopLook.box(ShopLook.WOOD, 6, ShopLook.DARK, 3))
	board.add_child(Words.title(28, "  %s  " % title, ShopLook.CREAM))
	board.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	board.grow_horizontal = Control.GROW_DIRECTION_BOTH
	board.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(board)


## What your team owns goes at the right end, where it takes no room from the shelves.
func hang(pile: PileRow) -> void:
	pile.solid()
	Spots.put(self, pile, Control.PRESET_CENTER_RIGHT)


func _draw() -> void:
	var wide := size.x / STRIPES
	var straight := HEIGHT - wide / 2.0
	for i in STRIPES:
		var color: Color = _stripes[i % 2]
		draw_circle(Vector2((i + 0.5) * wide, straight), wide / 2.0, color.darkened(0.12))
		draw_rect(Rect2(i * wide, 0, wide, straight), color)
	draw_rect(Rect2(0, 0, size.x, 6), Color(0, 0, 0, 0.18))
