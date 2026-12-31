extends PartLook
## A small racing wheel with red grips, buttons and a row of lights.

const RED := Color("c8322b")
const LIGHTS: Array[Color] = [Color("4fd35a"), Color("4fd35a"), Color("ffcf3a"), Color("ff5a3a"), Color("ff5a3a")]


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var wheel := Node3D.new()
	var radius := size.x * 0.38
	wheel.add_child(Meshes.ring(radius, 0.035, color, Vector3.ZERO, finish))
	wheel.add_child(Meshes.box(Vector3(radius * 2.0, 0.025, 0.11), color.lightened(0.12), Vector3.ZERO, "plain", 0.01))
	for side in [-1.0, 1.0]:
		wheel.add_child(Meshes.box(Vector3(0.05, 0.05, 0.13), RED, Vector3(side * radius, 0, 0), finish, 0.02))
		wheel.add_child(Meshes.cylinder(0.014, 0.02, RED, Vector3(side * 0.06, 0.02, 0.025), -1.0, "plain"))
	for i in LIGHTS.size():
		wheel.add_child(Meshes.ball(0.01, LIGHTS[i], Vector3((i - 2) * 0.03, 0.015, -0.035)))
	return SteeringColumn.make(size, wheel)
