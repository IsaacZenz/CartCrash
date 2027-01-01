class_name BuilderPose
extends RefCounted
## Where someone in the workshop is and what they are doing, small enough to send many times a second.
## Everything is measured from the workshop.

var at := Workshop.START
var yaw := 0.0
## How far they look up, in radians.
var pitch := 0.0
var is_low := false
## They hold the ladder.
var is_rolling := false
## Where the part in their hands is, and how it is colored.
var part := Transform3D.IDENTITY
var tint := GhostPart.Tint.NONE


func pack() -> Array:
	return [at, yaw, pitch, is_low, is_rolling, part.origin, part.basis.get_rotation_quaternion(), tint]


## Null when this didn't come from pack(), for example from a broken copy of the game.
static func unpack(from: Array) -> BuilderPose:
	if from.map(func(value: Variant) -> int: return typeof(value)) != [
			TYPE_VECTOR3, TYPE_FLOAT, TYPE_FLOAT, TYPE_BOOL, TYPE_BOOL, TYPE_VECTOR3, TYPE_QUATERNION, TYPE_INT]:
		return null
	var is_sane: bool = from[0].is_finite() and is_finite(from[1]) and is_finite(from[2]) and from[5].is_finite()
	if not is_sane or not from[6].is_normalized() or from[7] not in GhostPart.Tint.values():
		return null
	var pose := BuilderPose.new()
	pose.at = from[0]
	pose.yaw = from[1]
	pose.pitch = clampf(from[2], -PI / 2.0, PI / 2.0)
	pose.is_low = from[3]
	pose.is_rolling = from[4]
	pose.part = Transform3D(Basis(from[6]), from[5])
	pose.tint = from[7]
	return pose
