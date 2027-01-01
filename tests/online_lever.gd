class_name OnlineLever
extends RefCounted
## The part of the online test about the start lever. The host and a friend take turns pulling it, and
## the first time every friend asks to wait. Prints what each computer saw, for tools/check_online.py.

## The friend who pulls it in every second run.
const PULLER := "dolores"

var _has_waited := false
var _lever: LeverCorner


## Call this every step while building. `is_time` is true once everyone has built enough.
func look(workshop: Workshop, runs: int, me: String, is_host: bool, is_time: bool) -> void:
	if workshop.lever != _lever:
		_lever = workshop.lever
		_lever.counted.connect(func(is_go: bool, person: String) -> void: print("LEVER %s %s" % [person, is_go]))
	if Engine.get_physics_frames() % 30:
		return
	if _lever.is_counting():
		if not is_host and not _has_waited:
			_has_waited = true
			_lever.wanted.emit(false)
	elif is_time and (is_host if runs % 2 == 0 else me == PULLER):
		_lever.wanted.emit(true)
