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
## Hits by big weapons, on anything.
var _blows := 0


func _init(run: CrashRun, duel: Duel) -> void:
	_run = run
	_duel = duel
	run.crowd.knocked.connect(func(_who: int, _ragdoll: Ragdoll) -> void: knockouts += 1)
	run.guns.struck.connect(func(_at: Vector3, _size: float) -> void: _blows += 1)
	run.rival.sawed.connect(func(_at: Vector3) -> void: _sawed += 1)


func note_speed() -> void:
	_top_speed = maxf(_top_speed, _run.player.linear_velocity.length())


func note_tipping() -> void:
	_tipped = minf(_tipped, _run.rival.global_basis.y.y)


func line(crashed: bool) -> String:
	var mine := _run.player
	var theirs := _run.rival
	return " ".join([
		"ROUND run=%d arms/legs lost=%s" % [_duel.run_number, _limbs_lost()],
		"cond=%.2f/%.2f" % [mine.condition(), theirs.condition()],
		"%s vs %s with %s" % [_duel.cart_name, _duel.rival_name, "+".join(_duel.rivals)],
		"crash=%s top=%.1f" % [crashed, _top_speed],
		"hit=%.1f/%.1f" % [mine.hardest_hit, theirs.hardest_hit],
		"lost=%d/%d %d/%d" % [_lost(mine), mine.parts.size(), _lost(theirs), theirs.parts.size()],
		"little=%s/%s" % [mine.has_little_guy(), theirs.has_little_guy()],
		"cargo=%d beaten=%d dropped=%d" % [_run.cargo.spilled, _duel.rivals_beaten, _run.purse.lost],
		"home=(%s) knockouts=%d" % [Materials.words(_run.crowd.earned), knockouts],
		"driver=%s/%s" % [mine.has_driver(), theirs.has_driver()],
		"at=%s,%s" % [_place(mine), _place(theirs)],
		"tipped=%.2f sawed=%d blows=%d" % [_tipped, _sawed, _blows],
		"speed=%.1f/%.1f" % [mine.linear_velocity.length(), theirs.linear_velocity.length()],
	])


func _lost(cart: Cart) -> int:
	return cart.parts.size() - cart.attached_count()


func _place(cart: Cart) -> Vector3:
	return cart.global_position.snapped(Vector3.ONE * 0.1)


## Such as "1/0 2/1": first your side, then the rival's.
func _limbs_lost() -> String:
	var lost := {_run.player: [_run.player.arms_off.size(), 0], _run.rival: [_run.rival.arms_off.size(), 0]}
	for node in _run.get_children():
		if node is Ragdoll:
			var whose: Array = lost[_run.player if node.is_mine() else _run.rival]
			for limb: String in node.popped:
				whose[int(limb.begins_with("leg"))] += 1
	return " ".join(lost.values().map(func(pair: Array) -> String: return "%d/%d" % pair))
