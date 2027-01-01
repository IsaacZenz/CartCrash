class_name Lesson
extends RefCounted
## One thing that a new player learns by doing it: what to say, what to point at, and how to tell
## that they did it.

## LessonBook remembers it by this name.
var id: String
## Returns the line to show, in the words of KeyHints. "" shows only the arrow.
var words: Callable
## Returns the spot to point at, or Vector3.INF for nothing.
var spot: Callable
var is_done: Callable
## After this many seconds the next one gets its turn, and this one comes back another time.
var patience := INF


func _init(name: String, to_say: Callable, to_show: Callable, done: Callable, seconds := INF) -> void:
	id = name
	words = to_say
	spot = to_show
	is_done = done
	patience = seconds
