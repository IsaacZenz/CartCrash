extends PartLook
## A whaler's gun on a post, with a drum of rope below. "Loaded" is the harpoon, until it is fired.

const ROPE := Color("c9b285")
const WOOD := Color("7a5636")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var base := -size.y / 2.0
	var line := size.y * 0.3
	root.add_child(Meshes.cylinder(0.15, 0.04, color.darkened(0.3), Vector3(0, base + 0.02, 0), -1.0, finish))
	root.add_child(Meshes.cylinder(0.05, line - base, color, Vector3(0, (line + base) / 2.0, 0), -1.0, finish))
	root.add_child(bar(Vector3(0, line, 0.3), Vector3(0, line, -size.z / 2.0), 0.075, color, finish, 0.06))
	root.add_child(lay_down(Meshes.ring(0.08, 0.025, color.darkened(0.3), Vector3(0, line, -size.z / 2.0 + 0.03), finish)))
	root.add_child(bar(Vector3(0, line, 0.3), Vector3(0, line - 0.14, size.z / 2.0), 0.04, WOOD, "wood"))
	var drum := Vector3(0, base + 0.2, -0.18)
	for side: float in [-1.0, 1.0]:
		var end := Vector3(side * 0.11, 0, 0)
		root.add_child(bar(drum + end, drum + end * 1.2, 0.13, color.darkened(0.2), finish))
	for i in 5:
		var turn := Meshes.ring(0.11, 0.05, ROPE, drum + Vector3((i - 2) * 0.042, 0, 0), "fabric")
		turn.rotation.z = PI / 2.0
		root.add_child(turn)
	var loaded := ShellLook.harpoon(0.9)
	loaded.name = "Loaded"
	loaded.position = Vector3(0, line, -size.z / 2.0 - 0.1)
	root.add_child(loaded)
	return root
