class_name Surroundings
extends Node3D
## The world around the road. Builds it again when the next run is on another hill.

## The number of the level, and whether both sides are the same.
var _shown := []


func refresh(context: RunContext) -> void:
	var now := [context.ground.level.number, context.ground.is_mirrored]
	if _shown == now:
		return
	_shown = now
	for old in get_children():
		# Right away, or two hills would lie on top of each other for a moment.
		remove_child(old)
		old.queue_free()
	add_child(Daylight.new(context.ground.level.place))
	add_child(Hill.new(context))
