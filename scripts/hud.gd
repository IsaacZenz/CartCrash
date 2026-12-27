class_name Hud
extends CanvasLayer
## All on-screen text.

var _top := _label(30)
var _big := _label(64)
var _detail := _label(28)
var _bottom := _label(24)
var _speed := _label(34)


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_put(root, _top, 0.0, 22, 62)
	_put(root, _big, 0.0, 84, 170)
	_put(root, _detail, 0.0, 176, 216)
	_put(root, _bottom, 1.0, -86, -20)
	_put(root, _speed, 1.0, -70, -20)
	_speed.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func show_ready(mine: String, theirs: String) -> void:
	_top.text = "You: %s     Rival: %s" % [mine, theirs]
	_big.text = "Ready to roll?"
	_detail.text = "Press Space to go"
	_bottom.text = "Pick a cart: 1 Soapbox   2 Brick   3 Lancer\nSteer: A and D or arrow keys     Brake: S     New crash: R"


func show_ride() -> void:
	_big.text = ""
	_detail.text = ""
	_bottom.text = ""


func show_crash() -> void:
	_top.text = ""
	_big.text = ""


func show_knockout(is_mine: bool) -> void:
	_detail.text = "" if is_mine else "Their Little Guy is down!"
	if is_mine:
		_big.text = "Your Little Guy!"


func show_result(crashed: bool, safe: bool, got_rival: bool, tally: String) -> void:
	if not crashed:
		_big.text = "You missed each other"
		_detail.text = "No crash this time."
	elif safe:
		_big.text = "Little Guy is safe!"
		_detail.text = "And you knocked theirs out." if got_rival else "Theirs held on too."
	else:
		_big.text = "Little Guy is out cold"
		_detail.text = "At least you got theirs." if got_rival else "Theirs is still sitting there."
	_top.text = tally
	_bottom.text = "Space: crash again     1 Soapbox   2 Brick   3 Lancer     Esc: quit"


func set_speed(metres_per_second: float, riding: bool) -> void:
	_speed.text = "%d mph" % roundi(metres_per_second * 2.237) if riding else ""


func _label(size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_outline_color", Color("26303d"))
	label.add_theme_constant_override("outline_size", maxi(8, size / 5))
	return label


func _put(root: Control, label: Label, anchor_y: float, top: int, bottom: int) -> void:
	label.anchor_right = 1.0
	label.anchor_top = anchor_y
	label.anchor_bottom = anchor_y
	label.offset_left = 30
	label.offset_right = -30
	label.offset_top = top
	label.offset_bottom = bottom
	root.add_child(label)
