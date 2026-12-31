extends PartLook
## A plank with steel straps wrapped around it.

const PLANK := preload("res://parts/looks/board.gd")
const STEEL := Color("7d8488")
const STRAPS := 4


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	# The straps stick out a little, so the wood is slightly thinner than the whole part.
	var wood := Vector3(size.x - 0.02, size.y - 0.02, size.z)
	var root: Node3D = PLANK.build(wood, color, finish)
	for i in STRAPS:
		var z := size.z * 0.8 * (i / (STRAPS - 1.0) - 0.5)
		root.add_child(Meshes.box(Vector3(size.x, size.y, 0.1), STEEL, Vector3(0, 0, z), "metal", 0.004))
		for x: float in [-0.3, 0.3]:
			root.add_child(Meshes.ball(0.013, STEEL.darkened(0.35), Vector3(x * size.x, size.y / 2.0, z), "metal"))
	return root
