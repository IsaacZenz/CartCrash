class_name ScavengeHud
extends CanvasLayer
## Words on screen while everyone grabs scrap: the clock, what you have, and what you can do.

const KEYS := "WASD: move     Space: jump     Mouse: look     V: first or third person     %s"
const HURRY := 10.0
const LATE := Color("ff8a5c")

var _clock := Words.make(54)
var _pile := PileRow.new()
var _hands := HandsBox.new()
var _news := Words.make(30)
var _hint := Words.make(24)
var _keys := Words.make(17)
var _run: CrashRun
var _shop: Shop
var _news_for := 0.0


func _ready() -> void:
	var root := Words.layer()
	add_child(root)
	Words.put(root, _clock, 0.0, 14, 84)
	Words.put(root, _news, 0.0, 128, 210)
	Words.put(root, _hint, 1.0, -190, -54)
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	Words.put(root, _keys, 1.0, -44, -18)
	_pile.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE, Control.PRESET_MODE_MINSIZE, 90)
	root.add_child(_pile)
	_hands.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
	_hands.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	root.add_child(_hands)
	visible = false


func follow(run: CrashRun, shop: Shop, is_guest: bool) -> void:
	_run = run
	_shop = shop
	_keys.text = KEYS % ("" if is_guest else "Enter: head back early")
	run.decided.connect(_on_decided)
	run.crowd.banked.connect(_on_banked)
	run.crowd.knocked.connect(_on_knocked)


## Shows a line for a few seconds.
func tell(words: String, seconds := 3.0) -> void:
	_news.text = words
	_news_for = seconds


func _process(delta: float) -> void:
	visible = _run.phase == CrashRun.Phase.SCAVENGE
	if not visible:
		return
	_news_for -= delta
	if _news_for < 0.0:
		_news.text = ""
	var left := _run.crowd.time_left
	_clock.text = str(ceili(left))
	_clock.modulate = LATE if left < HURRY else Color.WHITE
	_pile.show_pile(_shop.pile)
	var me := _run.crowd.find("blue", _run.my_seat)
	_hint.text = _run.crowd.hints[_run.crowd.walkers.find(me)] if me else ""
	_hands.visible = me != null and not me.is_down
	if _hands.visible:
		_show_hands(me)


func _show_hands(me: Walker) -> void:
	var tank := GearLibrary.find(me.gear).holds if me.gear else 0
	_hands.show_load(me.missing, _run.crowd.loads[_run.crowd.walkers.find(me)], tank)


func _on_decided(crashed: bool) -> void:
	if crashed:
		var news := ResultText.headline(_run) + "\n" + ResultText.bad_news(_run) + ResultText.good_news(_run)
		tell(news + "Grab what you can and take it to your bin!", 5.0)


func _on_banked(team: String, _bodies: Array, amount: Dictionary, perfect: String) -> void:
	if team == "red":
		return
	if perfect:
		tell("A perfect %s! It's yours to use again." % PartLibrary.find(perfect).name_shown())
	else:
		tell("+ " + Materials.words(amount), 2.0)


func _on_knocked(_who: int, _ragdoll: Ragdoll) -> void:
	var team := _run.crowd.walkers.filter(func(walker: Walker) -> bool: return walker.is_mine())
	if team.all(func(walker: Walker) -> bool: return walker.is_down):
		tell("Everybody's unconscious..." if team.size() > 1 else "You're out cold...", 5.0)
