class_name Hud
extends CanvasLayer
## Puts the right words on screen for what is happening in the run.

const MPH := 2.237
## Seconds that news stays up.
const NEWS_TIME := 5.0

var _root := Words.layer()
var _top := Words.make(30)
var _big := Words.make(64)
var _detail := Words.make(28)
var _bottom := Words.make(24)
var _speed := Words.make(34)
var _rule := Words.make(18)
var _news := Words.make(24)
var _run: CrashRun
var _duel: Duel
## True when a friend's computer runs the game.
var _is_guest := false


func _ready() -> void:
	add_child(_root)
	Words.put(_root, _top, 0.0, 22, 62)
	Words.put(_root, _big, 0.0, 84, 170)
	Words.put(_root, _detail, 0.0, 176, 216)
	Words.put(_root, _bottom, 1.0, -86, -20)
	Words.put(_root, _speed, 1.0, -70, -20)
	Words.put(_root, _news, 0.0, 262, 298)
	Words.put(_root, _rule, 1.0, -112, -88)
	_speed.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func follow(run: CrashRun, duel: Duel, is_guest: bool) -> void:
	_is_guest = is_guest
	_run = run
	_duel = duel
	run.crash_started.connect(func(_at: Vector3) -> void: _clear())
	run.finished.connect(_on_finished)
	for cart: Cart in [run.player, run.rival]:
		cart.rider_lost.connect(_on_rider_lost)
		cart.limb_lost.connect(_on_limb_lost)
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


## On a friend's computer: whether both saw the same crash, for testing the connection.
func tell_tally(same: int, runs: int, delay: int) -> void:
	_bottom.text += "\nSame result as the host: %d of %d     Delay: %d ms" % [same, runs, delay]


## You joined, but the host is in the middle of a run.
func wait_for_host() -> void:
	_clear()
	_big.text = "You're in!"
	_detail.text = "You ride along from the next run."


func show_rival_rule(keeps_damage: bool) -> void:
	_rule.text = "N: skip to the next place     K: rival keeps its damage (%s)" % ("on" if keeps_damage else "off")


func _process(_delta: float) -> void:
	_root.visible = _run.phase != CrashRun.Phase.SCAVENGE
	var is_riding := _run.phase == CrashRun.Phase.RIDE
	if is_riding and _bottom.text:
		_clear()
	_speed.text = "%d mph" % roundi(Motion.speed(_run.player) * MPH) if is_riding else ""


func _clear() -> void:
	for label: Label in [_top, _big, _detail, _bottom, _rule]:
		label.text = ""


func _show_ready() -> void:
	var level := _duel.level()
	_top.text = "%s     Run %d     Prize: $%d" % [level.words(), _duel.run_number, _run.setup.prize]
	if level.step == 0 and _duel.run_number == 1:
		tell_news("%s. %s" % [level.place.title, level.place.about])
	_big.text = ""
	_rule.text = ""
	_detail.text = RivalCast.announce(_run.setup.rivals) + "\n" + _duel.note
	if _is_guest:
		_bottom.text = (
			"Your friend drives. A and D: %s     V: first or third person     O: play with friends     Esc: pause\n"
			% ("swing your platform" if _run.player.swivel.is_manned_by(_run.my_seat) else "lean")
			+ "Mouse: look around     Wheel: zoom")
		return
	_bottom.text = (
		"Space: go     B: back to building     A and D: steer     S: brake     V: first or third person\n"
		+ "Mouse: look around     Wheel: zoom     O: play with friends     R: start over     Esc: pause")
	show_rival_rule(_duel.rival_keeps_damage)


func _on_rider_lost(cart: Cart, is_little_guy: bool, _ragdoll: Ragdoll) -> void:
	if not is_little_guy:
		return
	if cart == _run.player:
		_big.text = "Your Little Guy!"
	else:
		_detail.text = "Their Little Guy is down!"


func _on_limb_lost(_at: Vector3, limb: String) -> void:
	_top.text = "There goes %s!" % ("an arm" if limb.begins_with("arm") else "a leg")


func _on_finished(crashed: bool) -> void:
	var message := ResultText.describe(_run, crashed, _duel.run_number)
	_big.text = message[0]
	_detail.text = message[1]
	_bottom.text = "The host picks what's next" if _is_guest else message[2]
	var left := roundi(_run.player.condition() * 100.0)
	_top.text = "Your cart: %d%% left     You took home: %s" % [left, Materials.words(_run.crowd.earned)]

