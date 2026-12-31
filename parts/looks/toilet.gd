extends PartLook
## A toilet, seat down.

const CHROME := Color("c8ccd0")


static func build(_size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(0.15, 0.3, color, Vector3(0, -0.2, -0.04), 0.11, finish))
	var bowl := Meshes.ball(0.24, color, Vector3(0, -0.04, -0.09), finish)
	bowl.scale = Vector3(0.88, 0.75, 1.1)
	root.add_child(bowl)
	var seat := Meshes.cylinder(0.24, 0.035, color.lightened(0.3), Vector3(0, 0.08, -0.09), -1.0, finish)
	seat.scale.z = 1.12
	root.add_child(seat)
	root.add_child(Meshes.box(Vector3(0.44, 0.34, 0.17), color, Vector3(0, 0.18, 0.23), finish, 0.03))
	root.add_child(Meshes.box(Vector3(0.47, 0.04, 0.2), color, Vector3(0, 0.36, 0.23), finish, 0.015))
	root.add_child(Meshes.box(Vector3(0.09, 0.025, 0.025), CHROME, Vector3(-0.13, 0.27, 0.13), "metal"))
	return root
