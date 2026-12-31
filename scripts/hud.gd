class_name Hud
extends CanvasLayer
## All on-screen text.

var _top := _label(30)
var _big := _label(64)
var _detail := _label(28)
var _bottom := _label(24)
var _speed := _label(34)
var _rule := _label(18)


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
	_put(root, _rule, 1.0, -112, -88)
	_speed.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func show_ready(run: int, beaten: int, note: String) -> void:
	_top.text = "Run %d against this rival     Rivals beaten: %d" % [run, beaten]
	_big.text = ""
	_detail.text = note
	_bottom.text = "Space: go     A and D: steer     S: brake     R: give up and start over\nNew cart: 1 Soapbox   2 Brick   3 Lancer"


func name_cart(title: String, condition: float) -> void:
	_big.text = "%s: %d%%" % [title, roundi(condition * 100.0)]


func set_note(note: String) -> void:
	_detail.text = note


func set_rival_rule(keeps_damage: bool) -> void:
	_rule.text = "K: rival keeps its damage (%s)" % ("on" if keeps_damage else "off")


func show_ride() -> void:
	for label: Label in [_top, _big, _detail, _bottom, _rule]:
		label.text = ""


func show_crash() -> void:
	show_ride()


func show_knockout(is_mine: bool) -> void:
	if is_mine:
		_big.text = "Your Little Guy!"
	else:
		_detail.text = "Their Little Guy is down!"


func show_arm() -> void:
	_top.text = "There goes an arm!"


func show_result(crashed: bool, safe: bool, got_rival: bool, run: int, condition: float) -> void:
	_top.text = "Your cart: %d%% left" % roundi(condition * 100.0)
	if got_rival and safe:
		_big.text = "You got their Little Guy!"
		_detail.text = "It took %d %s." % [run, "run" if run == 1 else "runs"]
		_bottom.text = "Space: patch up and face a new rival     R: start over     Esc: quit"
		return
	if not crashed:
		_big.text = "You missed each other"
		_detail.text = ""
	elif got_rival:
		_big.text = "Both Little Guys are out"
		_detail.text = "Nobody wins that one. Run it again."
	elif safe:
		_big.text = "Both Little Guys held on"
		_detail.text = "What's left of your cart goes again."
	else:
		_big.text = "They got your Little Guy"
		_detail.text = "He climbs back on. Try again."
	_bottom.text = "Space: patch up and go again     R: give up and start over     Esc: quit"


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
