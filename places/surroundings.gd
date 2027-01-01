class_name Surroundings
extends Node3D
## The world around the road. Builds it again when the next run is on another hill.

var _shown := -1


## A run has already called Hill.use(), because it needs the ground to stand on.
func refresh() -> void:
	if _shown == Hill.level.number:
		return
	_shown = Hill.level.number
	for old in get_children():
		# Right away, or two hills would lie on top of each other for a moment.
		remove_child(old)
		old.queue_free()
	add_child(Daylight.new())
	add_child(Hill.new())
