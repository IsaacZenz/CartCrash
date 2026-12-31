class_name PoseHistory
## Remembers the last few moments the host described, and works out where everything was
## at any time in between. That is what makes the friend's screen smooth.

class Moment:
	var time: int
	## {number: [position, turn]}, for everything.
	var poses: Dictionary

const LENGTH := 60

var _moments: Array[Moment] = []


## Packets leave out things that haven't moved, so those carry over from the moment before.
func add(time: int, poses: Dictionary) -> void:
	if _moments and time < _moments[-1].time:
		return
	if not _moments or time > _moments[-1].time:
		var moment := Moment.new()
		moment.time = time
		moment.poses = _moments[-1].poses.duplicate() if _moments else {}
		_moments.append(moment)
	_moments[-1].poses.merge(poses, true)
	if _moments.size() > LENGTH:
		_moments.pop_front()


## Puts everything where it was at `time`.
func show(time: float, movers: Movers, delta: float) -> void:
	if not _moments:
		return
	while _moments.size() > 2 and _moments[1].time <= time:
		_moments.pop_front()
	var from := _moments[0]
	var to := _moments[mini(1, _moments.size() - 1)]
	var share := clampf(inverse_lerp(from.time, to.time, time), 0.0, 1.0) if to.time > from.time else 1.0
	for number: int in to.poses:
		var after: Array = to.poses[number]
		var before: Array = from.poses.get(number, after)
		movers.place(number, before[0].lerp(after[0], share), before[1].slerp(after[1], share), delta)
