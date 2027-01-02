class_name ScrapLessons
extends LessonSet
## After the crash: grab something, bring it to your bin, and hit someone. It only looks at what
## every computer has, because a friend's computer doesn't know the host's LootList.

## Scrap higher up than this is still flying, or in someone's hands.
const LYING := 0.6
const BELOW_CLOCK := 74.0
const HIT_TIME := 12.0

var _run: CrashRun
var _has_grabbed := false
var _has_banked := false
var _has_hit := false


func _init(run: CrashRun) -> void:
	_run = run
	down = BELOW_CLOCK
	_add_walking()
	lessons.append_array([
		Lesson.new("grab", func() -> String: return "Grab some scrap", _point_scrap,
			func() -> bool: return _has_grabbed),
		# What you hold already says to take it to your bin, at the bottom of the screen.
		Lesson.new("bin", func() -> String: return "", _point_bin, func() -> bool: return _has_banked),
		Lesson.new("hit", func() -> String: return "Left click: hit whoever wants your scrap", _point_rival,
			func() -> bool: return _has_hit, HIT_TIME),
	])
	run.crowd.swung.connect(func(who: int, _has_club: bool) -> void:
		_has_hit = _has_hit or run.crowd.walkers[who] == _me())


func watch(_delta: float) -> void:
	var me := _me()
	if not me or me.is_down:
		return
	_follow_steps(me.global_position)
	var is_loaded := not _load().is_empty()
	_has_banked = _has_banked or (_has_grabbed and not is_loaded and _bin().is_close(me.global_position))
	_has_grabbed = _has_grabbed or is_loaded


func can_teach() -> bool:
	return _me() != null and not _me().is_down


func _me() -> Walker:
	return _run.crowd.find(Teams.mine, _run.my_seat)


func _load() -> Array:
	return _run.crowd.loads[_run.crowd.walkers.find(_me())]


func _bin() -> ScrapBin:
	return _run.crowd.bins[Teams.mine]


func _point_scrap() -> Vector3:
	var lying := _run.get_children().filter(func(node: Node) -> bool:
		return node is LooseScrap and node.visible and _height(node.global_position) < LYING)
	return _nearest(lying) + Vector3.UP * 0.3


## To the bin, or to more scrap once you dropped what you had.
func _point_bin() -> Vector3:
	return _bin().global_position + Vector3.UP * 2.7 if _load() else _point_scrap()


func _point_rival() -> Vector3:
	var awake := _run.crowd.walkers.filter(func(walker: Walker) -> bool:
		return not walker.is_mine() and not walker.is_down)
	return _nearest(awake) + Vector3.UP * 2.0


## Vector3.INF when there are none.
func _nearest(things: Array) -> Vector3:
	var from := _me().global_position
	var best := Vector3.INF
	for thing: Node3D in things:
		if from.distance_to(thing.global_position) < from.distance_to(best):
			best = thing.global_position
	return best


func _height(at: Vector3) -> float:
	return at.y - _run.context.ground.height(at.x, at.z)
