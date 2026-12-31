extends PartLook
## A toilet.


static func build(size: Vector3, color: Color) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(0.14, 0.35, color, Vector3(0, -0.18, -0.08), 0.24))
	root.add_child(Meshes.cylinder(0.27, 0.07, color.darkened(0.12), Vector3(0, 0.03, -0.08)))
	root.add_child(Meshes.box(Vector3(0.46, 0.42, 0.18), color, Vector3(0, 0.18, 0.24)))
	root.add_child(Meshes.box(Vector3(0.1, 0.04, 0.04), Color("c9a227"), Vector3(-0.12, 0.28, 0.13)))
	return root
