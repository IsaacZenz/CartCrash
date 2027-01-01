class_name ShopLook
## The colors, boxes and buttons of every menu. They match the stand on the hilltop: old wood, a red
## and cream roof, and paper price cards.

const WOOD := Color("4a3423")
const DARK := Color("2f2016")
const CARD := Color("6b4d33")
const CREAM := Color("efe6d2")
const PAPER := SignLook.PAPER
const RED := Color("b8382e")
const SALE := Color("f6c945")
const FOR_CASH := Color("8ee88a")


## Every menu uses this. Tabs ask for the "Tab" kind of button, and what is for sale for "Card".
static func theme() -> Theme:
	var look := Theme.new()
	look.default_font = SignLook.text_font()
	_set_button(look, "Button", [CARD, CARD.lightened(0.14), CARD.darkened(0.15), CARD.darkened(0.38)])
	look.set_type_variation("Tab", "Button")
	_set_button(look, "Tab", [DARK, CARD, CREAM, DARK])
	look.set_color("font_pressed_color", "Tab", DARK)
	look.set_color("font_hover_pressed_color", "Tab", DARK)
	look.set_type_variation("Card", "Button")
	_set_button(look, "Card", [PAPER, Color.WHITE, PAPER.darkened(0.12), PAPER.darkened(0.3)])
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		look.set_color(state, "Card", SignLook.INK)
	look.set_color("font_disabled_color", "Card", Color(SignLook.INK, 0.75))
	look.set_stylebox("normal", "LineEdit", box(Color.WHITE, 6, SignLook.FAINT, 2))
	look.set_stylebox("focus", "LineEdit", box(Color.TRANSPARENT, 6, SALE, 3))
	look.set_color("font_color", "LineEdit", SignLook.INK)
	look.set_color("caret_color", "LineEdit", SignLook.INK)
	look.set_color("font_placeholder_color", "LineEdit", SignLook.FAINT)
	var bar := box(CARD, 5)
	look.set_stylebox("grabber", "VScrollBar", bar)
	look.set_stylebox("grabber_highlight", "VScrollBar", box(CREAM.darkened(0.2), 5))
	look.set_stylebox("grabber_pressed", "VScrollBar", box(CREAM, 5))
	look.set_stylebox("scroll", "VScrollBar", box(DARK, 5))
	return look


static func box(color: Color, corner := 8, edge := Color.TRANSPARENT, edge_width := 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(corner)
	style.border_color = edge
	style.set_border_width_all(edge_width)
	style.set_content_margin_all(7)
	return style


## `colors` are for normal, hovered, pressed and disabled.
static func _set_button(look: Theme, kind: String, colors: Array) -> void:
	var states := ["normal", "hover", "pressed", "disabled"]
	for i in states.size():
		look.set_stylebox(states[i], kind, box(colors[i], 8, DARK, 2))
	look.set_stylebox("hover_pressed", kind, box(colors[2], 8, DARK, 2))
	look.set_stylebox("focus", kind, box(Color.TRANSPARENT, 8, SALE, 3))
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		look.set_color(state, kind, CREAM)
	look.set_color("font_disabled_color", kind, CREAM.darkened(0.3))
	look.set_color("icon_disabled_color", kind, Color(1, 1, 1, 0.7))
