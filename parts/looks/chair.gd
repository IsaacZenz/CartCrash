extends PartLook
## A kitchen chair with a tall back.


static func build(size: Vector3, color: Color) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(Vector3(size.x, 0.1, size.z), color, Vector3(0, 0.13, 0)))
	root.add_child(Meshes.box(Vector3(size.x, 0.95, 0.09), color.darkened(0.15), Vector3(0, 0.6, size.z / 2.0)))
	for x in [-0.24, 0.24]:
		for z in [-0.24, 0.24]:
			root.add_child(Meshes.box(Vector3(0.08, 0.3, 0.08), color.darkened(0.35), Vector3(x, -0.04, z)))
	return root
