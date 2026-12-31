class_name RunReport
extends RefCounted
## Sums up one run in a single line, yours first and the rival's second.

var knockouts := 0

var _run: CrashRun
var _duel: Duel
var _top_speed := 0.0
## How far the rival tipped at worst: 1 is upright, -1 upside down.
var _tipped := 1.0
## Showers of sparks from the rival's cart.
var _sawed := 0


func _init(run: CrashRun, duel: Duel) -> void:
	_run = run
	_duel = duel
	run.crowd.knocked.connect(func(_who: int, _ragdoll: Ragdoll) -> void: knockouts += 1)
	run.rival.sawed.connect(func(_at: Vector3) -> void: _sawed += 1)


func note_speed() -> void:
	_top_speed = maxf(_top_speed, _run.player.linear_velocity.length())


func note_tipping() -> void:
	_tipped = minf(_tipped, _run.rival.global_basis.y.y)


func line(crashed: bool) -> String:
	var mine := _run.player
	var theirs := _run.rival
	return " ".join([
		"ROUND run=%d limbs=%d" % [_duel.run_number, _limbs_lost()],
		"cond=%.2f/%.2f" % [mine.condition(), theirs.condition()],
		"%s vs %s crash=%s top=%.1f" % [_duel.cart_name, _duel.rival_name, crashed, _top_speed],
		"hit=%.1f/%.1f" % [mine.hardest_hit, theirs.hardest_hit],
		"lost=%d/%d %d/%d" % [_lost(mine), mine.parts.size(), _lost(theirs), theirs.parts.size()],
		"little=%s/%s" % [mine.has_little_guy(), theirs.has_little_guy()],
		"cargo=%d" % _run.cargo.spilled,
		"home=(%s) knockouts=%d" % [Materials.words(_run.crowd.earned), knockouts],
		"driver=%s/%s" % [mine.has_driver(), theirs.has_driver()],
		"at=%s,%s" % [_place(mine), _place(theirs)],
		"tipped=%.2f sawed=%d" % [_tipped, _sawed],
		"speed=%.1f/%.1f" % [mine.linear_velocity.length(), theirs.linear_velocity.length()],
	])


func _lost(cart: Cart) -> int:
	return cart.parts.size() - cart.attached_count()


func _place(cart: Cart) -> Vector3:
	return cart.global_position.snapped(Vector3.ONE * 0.1)


func _limbs_lost() -> int:
	var lost := _run.player.arms_off.size() + _run.rival.arms_off.size()
	for node in _run.get_children():
		if node is Ragdoll:
			lost += node.limbs_popped
	return lost
