class_name RideWatch
extends RefCounted
## Measures how smoothly the cart rolls down the hill on a friend's screen.

## How far the cart jumped between two frames, at worst.
var _worst_jump := 0.0
var _top_speed := 0.0
var _last_place := Vector3.ZERO


func look(run: CrashRun) -> void:
	if run.phase != CrashRun.Phase.RIDE:
		_last_place = Vector3.ZERO
		return
	var place := run.player.global_position
	if _last_place:
		_worst_jump = maxf(_worst_jump, place.distance_to(_last_place))
	_last_place = place
	_top_speed = maxf(_top_speed, Motion.speed(run.player))


func describe() -> String:
	return "worst step %.2f m, top speed %.0f m/s" % [_worst_jump, _top_speed]
