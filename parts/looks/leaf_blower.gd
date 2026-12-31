extends PartLook
## A garden leaf blower with its motor in front and its tube to the back.

const DARK := Color("26282b")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var motor := Vector3(0, -0.03, -size.z * 0.28)
	root.add_child(Meshes.box(Vector3(size.x * 0.8, size.y * 0.6, size.z * 0.4), color, motor, finish, 0.06))
	root.add_child(Meshes.box(Vector3(size.x * 0.84, 0.05, size.z * 0.28), DARK, motor, "plain", 0.02))
	for i in 4:
		var slot := Vector3(0, motor.y + (i - 1.5) * 0.035, -size.z * 0.485)
		root.add_child(Meshes.box(Vector3(size.x * 0.5, 0.014, 0.02), DARK, slot))
	var grip := size.y / 2.0 - 0.02
	root.add_child(Meshes.box(Vector3(0.05, 0.04, 0.24), DARK, Vector3(0, grip, motor.z), "rubber", 0.018))
	for z: float in [-0.1, 0.1]:
		root.add_child(Meshes.box(Vector3(0.045, 0.12, 0.04), DARK, Vector3(0, grip - 0.05, motor.z + z), "rubber"))
	var from := Vector3(0, -0.03, -size.z * 0.1)
	root.add_child(bar(from, Vector3(0, -0.03, size.z * 0.4), 0.085, DARK, "plain", 0.06))
	root.add_child(bar(Vector3(0, -0.03, size.z * 0.38), Vector3(0, -0.03, size.z * 0.5), 0.055, color, finish, 0.075))
	return root
