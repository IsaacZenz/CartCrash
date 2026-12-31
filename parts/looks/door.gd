extends PartLook
## A front door with two panels and a knob.


static func build(size: Vector3, color: Color) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(size, color))
	for y in [-0.36, 0.36]:
		root.add_child(Meshes.box(Vector3(size.x * 0.65, size.y * 0.33, size.z + 0.03), color.darkened(0.2), Vector3(0, y, 0)))
	root.add_child(Meshes.ball(0.06, Color("f0c94a"), Vector3(0.36, 0, -0.08)))
	return root
