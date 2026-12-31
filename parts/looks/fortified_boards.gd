extends PartLook
## A panel of boards with steel straps bolted across it.

const BOARDS := preload("res://parts/looks/boards.gd")
const STEEL := Color("7d8488")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root: Node3D = BOARDS.build(size, color, finish)
	for y in [-0.3, 0.3]:
		var strap := Vector3(size.x, 0.09, 0.02)
		root.add_child(Meshes.box(strap, STEEL, Vector3(0, y * size.y, -size.z * 0.55), "metal"))
		for i in 5:
			var at := Vector3((i - 2) * size.x * 0.22, y * size.y, -size.z * 0.55 - 0.014)
			root.add_child(Meshes.ball(0.018, STEEL.darkened(0.35), at, "metal"))
	return root
