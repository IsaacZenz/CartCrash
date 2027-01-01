class_name LessonSet
extends RefCounted
## The lessons for one part of the game, in order. Each kind of set watches the player for itself.

## Metres you walk before we believe that you know how.
const STROLL := 2.0
const WALK := "W A S D: walk     Mouse: look around"

## How far down the screen the words hang.
var down := 0.0
var lessons: Array[Lesson] = []

var _walked := 0.0
var _was_at := Vector3.INF


## Called every frame, before anyone asks whether a lesson is done.
func watch(_delta: float) -> void:
	pass


## False once what it looks at is gone.
func is_alive() -> bool:
	return true


## False while something else needs the player's eyes, such as a menu.
func can_teach() -> bool:
	return true


func _add_walking() -> void:
	lessons.append(Lesson.new("walk", func() -> String: return WALK, _nowhere, _has_walked))


func _follow_steps(at: Vector3) -> void:
	# A big jump is being put somewhere, not walking.
	if _was_at.is_finite() and at.distance_to(_was_at) < 1.0:
		_walked += at.distance_to(_was_at)
	_was_at = at


func _has_walked() -> bool:
	return _walked > STROLL


func _nowhere() -> Vector3:
	return Vector3.INF
