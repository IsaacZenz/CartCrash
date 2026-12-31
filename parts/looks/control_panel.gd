extends PartLook
## A slanted desk on a post, with a row of big buttons and a lever.

const BUTTONS: Array[Color] = [Color("d8342c"), Color("ffcf3a"), Color("4fb85a")]
const DARK := Color("2b2e30")
## How far the desk leans towards whoever sits at it, in radians.
const LEAN := 0.6


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var foot := -size.y / 2.0
	root.add_child(Meshes.box(Vector3(0.09, size.y * 0.8, 0.09), DARK, Vector3(0, foot + size.y * 0.4, 0), "metal"))
	root.add_child(Meshes.box(Vector3(0.26, 0.03, 0.26), DARK, Vector3(0, foot + 0.015, 0), "metal"))
	var desk := Node3D.new()
	desk.position.y = size.y / 2.0 - 0.13
	desk.rotation.x = LEAN
	desk.add_child(Meshes.box(Vector3(size.x, 0.1, size.z * 0.8), color, Vector3.ZERO, finish))
	for i in BUTTONS.size():
		var at := Vector3((i - 1) * 0.1, 0.055, 0.05)
		desk.add_child(Meshes.cylinder(0.042, 0.015, DARK, at, -1.0, "plain"))
		desk.add_child(Meshes.cylinder(0.033, 0.035, BUTTONS[i], at + Vector3.UP * 0.015, 0.028, "plain"))
	desk.add_child(Meshes.cylinder(0.01, 0.12, DARK, Vector3(0.09, 0.1, -0.07), -1.0, "metal"))
	desk.add_child(Meshes.ball(0.025, BUTTONS[0], Vector3(0.09, 0.165, -0.07)))
	root.add_child(desk)
	return root
