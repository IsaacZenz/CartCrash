extends PartLook
## A frame with a long arm standing up, and a big wooden fist on the end. "Arm" is what swings down: see
## ArmPath, which also says where it turns and how far the fist is.

const DARK := Color("5a3d26")
const ROPE := Color("c9b285")
const IRON := Color("4b4e52")
const PALM := Vector3(0.3, 0.3, 0.22)


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var floor_at := -size.y / 2.0
	var hinge := ArmPath.hinge(size)
	for side: float in [-1.0, 1.0]:
		var x := side * (size.x / 2.0 - 0.05)
		root.add_child(Meshes.box(Vector3(0.09, 0.08, size.z), DARK, Vector3(x, floor_at + 0.04, 0), finish))
		for z: float in [-1.0, 1.0]:
			var foot := Vector3(x, floor_at + 0.06, z * (size.z / 2.0 - 0.06))
			root.add_child(bar(foot, Vector3(x, hinge.y, 0), 0.038, color.darkened(0.15), finish))
	root.add_child(bar(hinge + Vector3.LEFT * size.x / 2.0, hinge + Vector3.RIGHT * size.x / 2.0, 0.035, IRON, "metal"))
	var arm := Node3D.new()
	arm.name = "Arm"
	arm.position = hinge
	arm.rotation.x = -ArmPath.RAISED
	root.add_child(arm)
	_add_arm(arm, color, finish)
	return root


## Measured from the hinge, with the arm straight up and its knuckles to the front.
static func _add_arm(arm: Node3D, color: Color, finish: String) -> void:
	var fist: float = PartLibrary.find("wooden_arm").arm_length
	arm.add_child(bar(Vector3(0, -0.12, 0), Vector3(0, fist - 0.1, 0), 0.085, color, finish, 0.062))
	for i in 5:
		arm.add_child(Meshes.ring(0.1, 0.03, ROPE, Vector3(0, 0.1 + i * 0.035, 0), "fabric"))
	arm.add_child(Meshes.cylinder(0.09, 0.07, IRON, Vector3(0, fist - 0.2, 0), -1.0, "metal"))
	var skin := color.lightened(0.12)
	arm.add_child(Meshes.box(PALM, skin, Vector3(0, fist, 0.02), finish, 0.05))
	for i in 4:
		var x := (i - 1.5) * 0.077
		arm.add_child(Meshes.box(Vector3(0.07, 0.15, 0.12), skin, Vector3(x, fist + 0.09, -0.12), finish, 0.03))
		arm.add_child(Meshes.box(Vector3(0.07, 0.13, 0.1), skin.darkened(0.08), Vector3(x, fist - 0.04, -0.13), finish, 0.03))
	arm.add_child(Meshes.box(Vector3(0.09, 0.22, 0.1), skin, Vector3(0.18, fist - 0.03, -0.07), finish, 0.035))
