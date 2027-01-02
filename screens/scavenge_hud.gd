class_name ScavengeHud
extends CanvasLayer
## Words on screen while everyone grabs scrap: the clock, what you have, and what you can do.

const KEYS: Array[String] = [
	"W A S D: move", "Space: jump", "Mouse: look", "V: first or third person", "Esc: pause",
	"Right click: pick up or put down", "Left click: punch or swing"]
const BARE: Array[String] = ["Left click: punch", "Left click: headbutt"]
const HURRY := 10.0

var _clock := SignLook.title(46)
var _pile := PileRow.new()
var _hands := HandsBox.new()
var _news := NewsSlip.new()
var _hint := KeyHints.new()
var _keys := KeyList.new()
var _run: CrashRun
var _shop: Shop


func _ready() -> void:
	var root := Words.layer()
	add_child(root)
	Spots.put(root, _pile, Control.PRESET_TOP_LEFT)
	var clock_sign := SignBoard.new(true, 2, 0.02)
	clock_sign.custom_minimum_size.x = 112
	_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_sign.add_child(_clock)
	Spots.put(root, clock_sign, Control.PRESET_CENTER_TOP)
	Spots.put(root, _news, Control.PRESET_CENTER_TOP, Vector2(0, 74))
	# Your hands are in the corner, because in the middle they would hide your feet and the scrap there.
	Spots.put(root, _hands, Control.PRESET_BOTTOM_LEFT)
	Spots.put(root, _hint, Control.PRESET_CENTER_BOTTOM)
	root.add_child(_keys)
	visible = false


func follow(run: CrashRun, shop: Shop, is_guest: bool) -> void:
	_run = run
	_shop = shop
	_pile.start_at(shop.pile)
	_keys.fill(KEYS if is_guest or run.setup.versus else KEYS + (["Enter: head back early"] as Array[String]))
	run.decided.connect(_on_decided)
	run.crowd.banked.connect(_on_banked)
	run.crowd.knocked.connect(_on_knocked)


## Shows a line for a few seconds.
func tell(words: String, seconds := 3.0) -> void:
	_news.tell(words.strip_edges(), seconds)


func _process(_delta: float) -> void:
	visible = _run.phase == CrashRun.Phase.SCAVENGE
	if not visible:
		return
	var left := _run.crowd.time_left
	var was := _clock.text
	_clock.text = str(ceili(left))
	if left < HURRY and _clock.text != was:
		Pop.jump(_clock)
	_clock.add_theme_color_override("font_color", SignLook.MIDDLING if left < HURRY else SignLook.PAPER)
	_pile.show_pile(_shop.pile)
	var me := _run.crowd.find(Teams.mine, _run.my_seat)
	_hint.say(_useful(_run.crowd.hints[_run.crowd.walkers.find(me)]) if me else "")
	_hands.visible = me != null and not me.is_down
	if _hands.visible:
		_show_hands(me)


## That you can punch is always true, so it only shows next to something else.
func _useful(hint: String) -> String:
	return "" if hint in BARE else hint.replace("\n", KeyHints.GAP)


func _show_hands(me: Walker) -> void:
	var tank := GearLibrary.find(me.gear).holds if me.gear else 0
	_hands.show_load(me.missing, _run.crowd.loads[_run.crowd.walkers.find(me)], tank)


func _on_decided(crashed: bool) -> void:
	if crashed and _run.setup.versus:
		tell(VersusWords.headline(_run) + "\nGrab what you can and take it to your bin!", 5.0)
	elif crashed:
		var news := ResultText.headline(_run) + "\n" + ResultText.bad_news(_run) + ResultText.good_news(_run)
		tell(news + "Grab what you can and take it to your bin!", 5.0)


func _on_banked(team: String, _bodies: Array, _amount: Dictionary, perfect: String) -> void:
	# What it is worth shows at the numbers themselves.
	if team == Teams.mine and perfect:
		tell("A perfect %s! It's yours to use again." % PartLibrary.find(perfect).name_shown())


func _on_knocked(_who: int, _ragdoll: Ragdoll) -> void:
	var team := _run.crowd.walkers.filter(func(walker: Walker) -> bool: return walker.is_mine())
	if team.all(func(walker: Walker) -> bool: return walker.is_down):
		tell("Everybody's unconscious..." if team.size() > 1 else "You're out cold...", 5.0)
