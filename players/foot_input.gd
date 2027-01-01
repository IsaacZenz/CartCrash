class_name FootInput
extends RefCounted
## What someone on foot wants to do. It is filled in by a keyboard, by a friend's computer or
## by a rival's brain. Presses are counted, so none gets lost between two looks at them.

## Which way to go, at most 1 long. The Y is not used.
var move := Vector3.ZERO
## Which way to face, in radians.
var yaw := 0.0
var jumps := 0
## Left mouse: swing, or throw.
var uses := 0
## Right mouse: pick up, or put down.
var grabs := 0
## F: use what is in your gear slot.
var gadgets := 0


func pack() -> Array:
	return [move, yaw, jumps, uses, grabs, gadgets]


## False when this didn't come from pack(), for example from a broken copy of the game.
func unpack(from: Array) -> bool:
	if from.map(func(value: Variant) -> int: return typeof(value)) != [
			TYPE_VECTOR3, TYPE_FLOAT, TYPE_INT, TYPE_INT, TYPE_INT, TYPE_INT]:
		return false
	if not from[0].is_finite() or not is_finite(from[1]):
		return false
	move = from[0].limit_length(1.0)
	yaw = from[1]
	jumps = from[2]
	uses = from[3]
	grabs = from[4]
	gadgets = from[5]
	return true
