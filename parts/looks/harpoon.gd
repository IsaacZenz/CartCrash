extends PartLook
## A harpoon with barbs, and rope around the shaft.

const WOOD := Color("8a6440")
const ROPE := Color("c9b285")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var tip := -size.z / 2.0
	var end := size.z / 2.0
	root.add_child(bar(Vector3(0, 0, end), Vector3(0, 0, tip + 0.3), 0.035, WOOD, "wood"))
	root.add_child(bar(Vector3(0, 0, tip + 0.7), Vector3(0, 0, tip + 0.25), 0.045, color.darkened(0.2), finish, 0.03))
	root.add_child(bar(Vector3(0, 0, tip + 0.28), Vector3(0, 0, tip), 0.075, color, finish, 0.002))
	for i in 4:
		var way := Vector3.UP.rotated(Vector3.BACK, PI / 2.0 * i + PI / 4.0)
		root.add_child(bar(Vector3(0, 0, tip + 0.2), way * 0.13 + Vector3(0, 0, tip + 0.42), 0.022, color, finish, 0.002))
	for i in 7:
		root.add_child(lay_down(Meshes.ring(0.058, 0.03, ROPE, Vector3(0, 0, 0.1 + i * 0.035), "fabric")))
	root.add_child(Meshes.box(Vector3(size.x, size.y, 0.08), color.darkened(0.4), Vector3(0, 0, end - 0.04), finish))
	return root
