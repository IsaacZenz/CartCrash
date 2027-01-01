class_name FortuneCard
extends CanvasLayer
## The slip of paper with your fortune, and what you won.

const SHOW_TIME := 7.0

var _paper := SignBoard.new(false, 16, -0.02)
var _fortune := Words.title(25)
var _prize_sign := SignBoard.new(true, 6)
var _prize := Words.title(22, "", SignLook.PAPER)
var _left := 0.0


func _ready() -> void:
	var root := Words.layer()
	add_child(root)
	var rows := VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_theme_constant_override("separation", 14)
	_paper.add_child(_fortune)
	_prize_sign.add_child(_prize)
	for thing: Control in [_paper, _prize_sign]:
		thing.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		rows.add_child(thing)
	Spots.put(root, rows, Control.PRESET_CENTER_TOP, Vector2(0, 120))
	clear()


func think() -> void:
	clear()
	_prize.modulate = Color.WHITE
	_prize_sign.visible = true
	_prize.text = "Professor Probably is having a vision..."
	_left = SHOW_TIME


func show_fortune(words: String, prize: Prize) -> void:
	_fortune.text = "\u201c%s\u201d" % words
	_paper.visible = true
	_prize.text = prize.words()
	_prize_sign.visible = true
	_prize.modulate = Vanity.RARITY_COLORS[Vanity.rarity(prize.item)] if prize.is_new() else ShopLook.FOR_CASH
	_left = SHOW_TIME


func clear() -> void:
	_paper.visible = false
	_prize_sign.visible = false


func _process(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			clear()
