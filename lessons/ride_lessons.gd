class_name RideLessons
extends LessonSet
## On the way down: what your keys do in your seat, and what this is all about.

## Seconds of holding a key before we believe that you know it.
const ENOUGH := 0.4
## The hill is short, so the keys can't have all of it.
const KEYS_TIME := 3.5
const GOAL := "Knock their Little Guy off. Keep yours on!"

var _run: CrashRun
var _held := 0.0


func _init(run: CrashRun) -> void:
	_run = run
	# Each seat does something else with the same keys.
	var job := "steer" if run.my_seat == "driver" else "lean"
	if run.mine().swivel.is_manned_by(run.my_seat):
		job = "swing"
	var words: String = {steer = "steer", lean = "lean", swing = "swing your platform"}[job]
	lessons = [
		Lesson.new(job, func() -> String: return "A and D: " + words, _nowhere,
			func() -> bool: return _held > ENOUGH, KEYS_TIME),
		Lesson.new("goal", func() -> String: return GOAL, _point_little_guy,
			func() -> bool: return _run.phase == CrashRun.Phase.CRASH),
	]


func watch(delta: float) -> void:
	if _run.phase == CrashRun.Phase.RIDE and KeyboardPilot.sideways() != 0.0:
		_held += delta


func _point_little_guy() -> Vector3:
	for part in _run.theirs().parts:
		if part.attached and part.is_little_guy():
			return part.visual.global_position + Vector3.UP * 0.9
	return Vector3.INF
