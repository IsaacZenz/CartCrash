class_name ArmPath
## Where a wooden arm turns, and where its fist is on the way down. Angles are in radians from straight
## up, towards the front. Everything is measured from the middle of the part.

## Leaning back a little, ready to go.
const RAISED := -0.25
## A bit below level.
const DOWN := 1.8
## How big the fist and the arm are, for what they hit.
const FIST := 0.2
const ARM := 0.07


static func hinge(size: Vector3) -> Vector3:
	return Vector3(0, size.y / 2.0 - 0.06, 0)


static func fist(def: PartDef, angle: float) -> Vector3:
	return hinge(def.size) + Vector3(0, cos(angle), -sin(angle)) * def.arm_length


## The fist and the arm behind it as boxes, each [place, half its size]. The bottom of the arm is left
## out, because it hardly moves.
static func boxes(def: PartDef, angle: float) -> Array:
	var turn := Basis(Vector3.RIGHT, -angle)
	var end := fist(def, angle)
	var half := def.arm_length * 0.35
	var middle := end - turn.y * (half + FIST)
	return [
		[Transform3D(turn, end), Vector3.ONE * FIST],
		[Transform3D(turn, middle), Vector3(ARM, half, ARM)],
	]


## A model shows the same angle as another one of the same part.
static func copy(from: Node3D, to: Node3D) -> void:
	if from.has_node("Arm"):
		to.get_node("Arm").rotation = from.get_node("Arm").rotation
