class_name Hud
extends CanvasLayer
## Puts the right words on screen for what is happening in the run.

const MPH := 2.237
## Seconds that news stays up.
const NEWS_TIME := 3.5

const KEYS: Array[String] = [
	"V: first or third person", "Mouse: look around", "Wheel: zoom", "O: play with friends", "Esc: pause"]
const HOST_KEYS: Array[String] = ["Space: go", "B: back to building", "A and D: steer", "S: brake", "R: start over",
	"N: skip to the next place"]

var _root := Words.layer()
var _sign := SignBoard.new(false, 14)
var _big := SignLook.title(40, SignLook.INK)
var _top := SignLook.text(19, SignLook.FAINT)
var _detail := SignLook.text(20)
var _hints := KeyHints.new()
var _speed_sign := SignBoard.new(true, 2, -0.02)
var _speed := SignLook.title(42)
var _keys := KeyList.new()
var _news := NewsSlip.new()
var _run: CrashRun
var _duel: Duel
## True when a friend's computer runs the game.
var _is_guest := false


func _ready() -> void:
	add_child(_root)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 2)
	for label: Label in [_big, _top, _detail]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rows.add_child(label)
	_sign.add_child(rows)
	# The sign keeps the height it starts with, so it has to start small.
	_clear()
	Spots.put(_root, _sign, Control.PRESET_CENTER_TOP)
	Spots.put(_root, _news, Control.PRESET_CENTER_TOP)
	Spots.put(_root, _hints, Control.PRESET_CENTER_BOTTOM)
	var speed := HBoxContainer.new()
	speed.add_child(_speed)
	speed.add_child(SignLook.title(20, SignLook.PAPER.darkened(0.15), "mph"))
	_speed_sign.add_child(speed)
	_root.add_child(_keys)
	Spots.put(_root, _speed_sign, Control.PRESET_BOTTOM_LEFT)


func follow(run: CrashRun, duel: Duel, is_guest: bool) -> void:
	_is_guest = is_guest
	_run = run
	_duel = duel
	run.crash_started.connect(func(_at: Vector3) -> void: _clear())
	run.finished.connect(_on_finished)
	for cart: Cart in [run.blue, run.red]:
		cart.rider_lost.connect(_on_rider_lost)
	_show_ready()


## Shows a line for a few seconds, whatever else is going on.
func tell_news(words: String) -> void:
	_news.tell(words, NEWS_TIME)


## On a friend's computer: whether both saw the same crash, for testing the connection.
func tell_tally(same: int, runs: int, delay: int) -> void:
	_hints.say("The host picks what's next\nSame result as the host: %d of %d. Delay: %d ms" % [same, runs, delay])


## You joined, but the host is in the middle of a run.
func wait_for_host() -> void:
	_clear()
	_say("You're in!", "", "You ride along from the next run.")


func show_rival_rule(keeps_damage: bool) -> void:
	var rule: Array[String] = ["K: rival keeps its damage (%s)" % ("on" if keeps_damage else "off")]
	_keys.fill(HOST_KEYS + KEYS + rule)


func _process(_delta: float) -> void:
	_root.visible = _run.phase != CrashRun.Phase.SCAVENGE
	var is_riding := _run.phase == CrashRun.Phase.RIDE
	if is_riding and _hints.visible:
		_clear()
	_speed_sign.visible = is_riding
	_keys.reminds = _run.phase in [CrashRun.Phase.READY, CrashRun.Phase.RESULT]
	_speed.text = str(roundi(Motion.speed(_run.mine()) * MPH))
	# They share a place, and news goes away by itself.
	_sign.visible = not _news.visible and [_big, _top, _detail].any(func(label: Label) -> bool: return label.visible)


func _clear() -> void:
	_say("", "", "")
	_hints.say("")


## Fills the sign at the top. Empty lines take no room, and an empty sign goes away.
func _say(big: String, small: String, detail: String) -> void:
	_big.text = big
	_top.text = small
	_detail.text = detail.strip_edges()
	for label: Label in [_big, _top, _detail]:
		label.visible = label.text != ""


## In a versus duel, before a ride. `ready` has the people who pressed Space.
func show_versus(ready: Array[String]) -> void:
	_say.callv(VersusWords.before(_run, ready))
	_hints.say(VersusWords.keys_before(_run, ready))
	_keys.fill(KEYS)


func _show_ready() -> void:
	if _run.setup.versus:
		show_versus([])
		return
	var level := _duel.level()
	# Only these three, because the carts are what to look at now.
	_say(level.title(), "%s     Prize $%d" % [level.round_words(), _run.setup.prize], "")
	if _is_guest:
		_hints.say(_job())
		_keys.fill(KEYS)
		return
	var job := "" if _run.my_seat == Crew.DRIVER else "     " + _job()
	_hints.say("Space: go     B: back to building" + job)
	show_rival_rule(_duel.rival_keeps_damage)


## What you do on the cart, and with which keys.
func _job() -> String:
	if _run.my_seat == Crew.DRIVER:
		return "You drive     A and D: steer     S: brake"
	var is_gunner := _run.mine().swivel.is_manned_by(_run.my_seat)
	var guns := "     Space: fire" if _run.mine().triggers.loaded_gun(_run.my_seat) else ""
	var job := "swing your platform" if is_gunner else "lean"
	return "%s drives     A and D: %s%s" % [Crew.name_in(Crew.DRIVER), job, guns]


## The only words during a crash, because this is what decides it.
func _on_rider_lost(cart: Cart, is_little_guy: bool, _ragdoll: Ragdoll) -> void:
	if is_little_guy:
		tell_news("Your Little Guy!" if cart == _run.mine() else "Their Little Guy is down!")


func _on_finished(crashed: bool) -> void:
	if _run.setup.versus:
		_say.callv(VersusWords.after(_run, crashed))
		_hints.say("The host picks what's next" if _is_guest else "Space: next round     Esc: pause")
		return
	var message := ResultText.describe(_run, crashed, _duel.run_number)
	var left := roundi(_run.mine().condition() * 100.0)
	var earned := Materials.words(_run.crowd.earned[Teams.mine])
	_say(message[0], "Your cart: %d%% left     You took home: %s" % [left, earned], message[1])
	_hints.say("The host picks what's next" if _is_guest else message[2])
