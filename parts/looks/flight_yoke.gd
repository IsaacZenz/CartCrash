extends PartLook
## The controls of a small airplane: two horns on a middle block, with a red button.

const FACE := Color("e8e4d6")
const RED := Color("d1342a")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var yoke := Node3D.new()
	var half := size.x * 0.4
	yoke.add_child(Meshes.box(Vector3(0.16, 0.05, 0.09), color.lightened(0.1), Vector3.ZERO, finish, 0.02))
	yoke.add_child(Meshes.cylinder(0.03, 0.015, FACE, Vector3(0, 0.03, 0), -1.0, "plain"))
	for side: float in [-1.0, 1.0]:
		var corner := Vector3(side * half, 0, 0.03)
		yoke.add_child(bar(Vector3(side * 0.06, 0, 0), corner, 0.02, color, finish))
		yoke.add_child(bar(corner, Vector3(side * half * 1.08, 0, -0.15), 0.026, color, "rubber"))
		yoke.add_child(Meshes.ball(0.026, color, corner, finish))
		yoke.add_child(Meshes.cylinder(0.013, 0.03, RED, Vector3(side * half * 1.06, 0.03, -0.12), -1.0, "plain"))
	return SteeringColumn.make(size, yoke)
