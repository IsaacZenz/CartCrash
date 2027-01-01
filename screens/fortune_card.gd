class_name FortuneCard
extends CanvasLayer
## The slip of paper with your fortune, and what you won.

const SHOW_TIME := 7.0

var _paper := SignBoard.new(false, 14, -0.02).firm()
var _fortune := Words.title(25)
var _prize := Words.title(21)
var _left := 0.0


func _ready() -> void:
	var root := Words.layer()
	add_child(root)
	var rows := VBoxContainer.new()
	rows.add_child(_fortune)
	rows.add_child(_prize)
	_paper.add_child(rows)
	Spots.put(root, _paper, Control.PRESET_CENTER_TOP, Vector2(0, 90))
	clear()


func think() -> void:
	_show("", "Professor Probably is having a vision...", SignLook.INK)


func show_fortune(words: String, prize: Prize) -> void:
	var color: Color = Vanity.RARITY_COLORS[Vanity.rarity(prize.item)] if prize.is_new() else SignLook.GOOD
	_show("\u201c%s\u201d" % words, prize.words(), color.darkened(0.55))


func clear() -> void:
	_paper.visible = false


func _show(fortune: String, prize: String, color: Color) -> void:
	_fortune.text = fortune
	_fortune.visible = fortune != ""
	_prize.text = prize
	_prize.add_theme_color_override("font_color", color)
	_left = SHOW_TIME
	PopUps.open(_paper, true)


func _process(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			clear()
