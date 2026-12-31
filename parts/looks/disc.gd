extends PartLook
## A trash can lid: a round plate with a rim, a step and a handle.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x / 2.0
	root.add_child(lay_down(Meshes.cylinder(radius, size.z * 0.5, color, Vector3.ZERO, -1.0, finish)))
	root.add_child(lay_down(Meshes.ring(radius * 1.02, 0.04, color.darkened(0.15), Vector3.ZERO, finish)))
	root.add_child(lay_down(Meshes.cylinder(radius * 0.7, size.z * 0.8, color, Vector3.ZERO, -1.0, finish)))
	for x in [-0.07, 0.07]:
		root.add_child(Meshes.box(Vector3(0.02, 0.03, 0.07), color.darkened(0.3), Vector3(x, 0, -0.06), finish))
	root.add_child(Meshes.box(Vector3(0.16, 0.03, 0.02), color.darkened(0.3), Vector3(0, 0, -0.095), finish))
	return root
