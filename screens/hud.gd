class_name Hud
extends CanvasLayer
## Puts the right words on screen for what is happening in the run.

const MPH := 2.237
## Seconds that news stays up.
const NEWS_TIME := 5.0

var _top := _label(30)
var _big := _label(64)
var _detail := _label(28)
var _bottom := _label(24)
var _speed := _label(34)
var _rule := _label(18)
var _news := _label(24)
var _run: CrashRun
var _duel: Duel
## True when a friend's computer runs the game.
var _is_guest := false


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
	_put(root, _news, 0.0, 226, 262)
	_put(root, _rule, 1.0, -112, -88)
	_speed.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func follow(run: CrashRun, duel: Duel, is_guest: bool) -> void:
	_is_guest = is_guest
	_run = run
	_duel = duel
	run.crash_started.connect(func(_at: Vector3) -> void: _clear())
	run.finished.connect(_on_finished)
	for cart: Cart in [run.player, run.rival]:
		cart.rider_lost.connect(_on_rider_lost)
		cart.arm_lost.connect(func(_at: Vector3) -> void: _top.text = "There goes an arm!")
	_show_ready()


func name_cart(cart: Cart, is_mine: bool) -> void:
	var title := "Your cart" if is_mine else "Their cart"
	_big.text = "%s: %d%%" % [title, roundi(cart.condition() * 100.0)]


## Shows a line for a few seconds, whatever else is going on.
func tell_news(words: String) -> void:
	_news.text = words
	get_tree().create_timer(NEWS_TIME, true, false, true).timeout.connect(func() -> void:
		if _news.text == words:
			_news.text = "")


func show_rival_rule(keeps_damage: bool) -> void:
	_rule.text = "K: rival keeps its damage (%s)" % ("on" if keeps_damage else "off")


func _process(_delta: float) -> void:
	var is_riding := _run.phase == CrashRun.Phase.RIDE
	if is_riding and _bottom.text:
		_clear()
	_speed.text = "%d mph" % roundi(Motion.speed(_run.player) * MPH) if is_riding else ""


func _clear() -> void:
	for label: Label in [_top, _big, _detail, _bottom, _rule]:
		label.text = ""


func _show_ready() -> void:
	_top.text = "Run %d against this rival     Rivals beaten: %d" % [_duel.run_number, _duel.rivals_beaten]
	_big.text = ""
	_rule.text = ""
	_detail.text = _duel.note
	if _is_guest:
		_bottom.text = (
			"Your friend drives. A and D: lean     V: first or third person     O: leave\n"
			+ "Mouse: look around     Wheel: zoom")
		return
	_bottom.text = (
		"Space: go     O: play with a friend     A and D: steer     S: brake     V: first or third person     R: start over\n"
		+ "Mouse: look around     Wheel: zoom     New cart: 1 Soapbox   2 Brick   3 Lancer")
	show_rival_rule(_duel.rival_keeps_damage)


func _on_rider_lost(cart: Cart, is_little_guy: bool, _ragdoll: Ragdoll) -> void:
	if not is_little_guy:
		return
	if cart == _run.player:
		_big.text = "Your Little Guy!"
	else:
		_detail.text = "Their Little Guy is down!"


func _on_finished(crashed: bool) -> void:
	var message := ResultText.describe(_run, crashed, _duel.run_number)
	_big.text = message[0]
	_detail.text = message[1]
	_bottom.text = "The host picks what's next" if _is_guest else message[2]
	var left := roundi(_run.player.condition() * 100.0)
	_top.text = "Your cart: %d%% left     Scrap knocked loose: %d" % [left, _run.cargo.spilled]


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
