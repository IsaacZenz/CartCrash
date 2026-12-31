extends PartLook
## A plain block. Wide ones get plank lines.


static func build(size: Vector3, color: Color) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(size, color))
	if size.x > 1.0 and size.y > 0.5:
		for y in [-0.18, 0.12]:
			root.add_child(Meshes.box(Vector3(size.x + 0.01, 0.03, size.z + 0.01), color.darkened(0.3), Vector3(0, y, 0)))
	return root
