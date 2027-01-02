class_name RunWitness
extends RefCounted
## Watches a run and puts into words what happens in it and where everything is. HostFeed sends that to
## friends, and Recorder keeps it for the replay theatre.

## Times a second to ask for poses.
const RATE := 30.0
## Things that moved less than this (metres, or about radians) are left out.
const STILL := 0.0005
## Every this many times, everything is in it, in case something got lost.
const FULL_EVERY := 10

var _movers: Movers
var _happenings: Happenings
## Gives the time in milliseconds.
var _clock: Callable
var _known := {}
var _since := 0.0
var _count := 0


func _init(run: CrashRun, clock: Callable) -> void:
	_clock = clock
	_movers = Movers.new(run)
	_happenings = Happenings.new(run, _movers, clock)


## Call this every frame with the real seconds since the last one. True when it is time to look again.
func is_due(seconds: float) -> bool:
	_since += seconds
	if _since < 1.0 / RATE:
		return false
	_since = fmod(_since, 1.0 / RATE)
	return true


## Everything that happened since the last time. See Happenings.
func happened() -> Array:
	return _happenings.take()


## Where everything is that moved since the last time. See PosePacket.
func poses(run_id := 0) -> Array[PackedByteArray]:
	return PosePacket.pack(_clock.call(), run_id, _changed_poses())


func _changed_poses() -> Dictionary:
	var is_full := _count % FULL_EVERY == 0
	_count += 1
	var changed := {}
	for number in _movers.count():
		var pose := _movers.pose_of(number)
		if is_full or not _known.has(number) or _has_moved(_known[number], pose):
			changed[number] = pose
			_known[number] = pose
	return changed


func _has_moved(before: Transform3D, now: Transform3D) -> bool:
	return (before.origin.distance_to(now.origin) > STILL
		or before.basis.x.distance_to(now.basis.x) > STILL or before.basis.y.distance_to(now.basis.y) > STILL)
