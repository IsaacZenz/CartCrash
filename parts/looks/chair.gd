extends PartLook
## A kitchen chair. The back is low enough for the driver to see over.

const BACK := 0.62
const LEG := 0.05


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var wide := size.x / 2.0 - LEG / 2.0
	root.add_child(Meshes.box(Vector3(size.x, 0.05, size.z), color, Vector3(0, 0.155, 0), finish, 0.02))
	for x in [-wide, wide]:
		root.add_child(Meshes.box(Vector3(LEG, 0.31, LEG), color.darkened(0.15), Vector3(x, -0.02, -wide), finish))
		var post := Vector3(LEG, 0.31 + BACK, LEG)
		root.add_child(Meshes.box(post, color.darkened(0.15), Vector3(x, -0.02 + BACK / 2.0, wide), finish))
		root.add_child(Meshes.box(Vector3(0.03, 0.03, size.z), color.darkened(0.2), Vector3(x, -0.05, 0), finish))
	for rail in [[0.32, 0.05], [0.72, 0.11]]:
		root.add_child(Meshes.box(Vector3(size.x, rail[1], 0.03), color, Vector3(0, rail[0], wide), finish))
	for x in [-0.15, -0.05, 0.05, 0.15]:
		root.add_child(Meshes.cylinder(0.012, 0.36, color.darkened(0.1), Vector3(x, 0.51, wide), -1.0, finish))
	return root
