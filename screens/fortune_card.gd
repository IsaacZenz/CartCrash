class_name FortuneCard
extends CanvasLayer
## The slip of paper with your fortune, and what you won. Also the hints at the booth and the mirror.

const PAPER := Color("f6edd3")
const INK := Color("3b2a1d")
const SHOW_TIME := 7.0

var _hint := KeyHints.new()
var _paper := PanelContainer.new()
var _fortune := Label.new()
var _prize := Words.make(26)
var _left := 0.0


func _ready() -> void:
	var root := Words.layer()
	add_child(root)
	Spots.put(root, _hint, Control.PRESET_CENTER, Vector2(0, 113))
	Words.put(root, _prize, 0.0, 268, 306)
	var middle := CenterContainer.new()
	middle.set_anchors_preset(Control.PRESET_TOP_WIDE)
	middle.offset_top = 176
	middle.offset_bottom = 262
	middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(middle)
	var style := ShopLook.box(PAPER, 3, PAPER.darkened(0.25), 2)
	style.set_content_margin_all(16)
	style.shadow_size = 8
	_paper.add_theme_stylebox_override("panel", style)
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.pivot_offset_ratio = Vector2(0.5, 0.5)
	_paper.rotation = -0.02
	middle.add_child(_paper)
	_fortune.add_theme_font_size_override("font_size", 25)
	_fortune.add_theme_color_override("font_color", INK)
	_paper.add_child(_fortune)
	clear()


## What E does here, or "".
func hint(words: String) -> void:
	_hint.say(words)


func think() -> void:
	clear()
	_prize.modulate = Color.WHITE
	_prize.text = "Professor Probably is having a vision..."
	_left = SHOW_TIME


func show_fortune(words: String, prize: Prize) -> void:
	_fortune.text = "\u201c%s\u201d" % words
	_paper.visible = true
	_prize.text = prize.words()
	_prize.modulate = Vanity.RARITY_COLORS[Vanity.rarity(prize.item)] if prize.is_new() else ShopLook.FOR_CASH
	_left = SHOW_TIME


func clear() -> void:
	_paper.visible = false
	_prize.text = ""


func _process(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			clear()
