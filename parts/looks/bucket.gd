extends PartLook
## A metal pail, upside down to sit on, with its handle hanging at the side.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(size.x * 0.5, size.y, color, Vector3.ZERO, size.x * 0.38, finish))
	root.add_child(Meshes.ring(size.x * 0.53, 0.04, color.darkened(0.2), Vector3(0, -size.y / 2.0 + 0.02, 0), finish))
	root.add_child(Meshes.ring(size.x * 0.39, 0.02, color.darkened(0.2), Vector3(0, size.y / 2.0, 0), finish))
	var handle := Meshes.ring(size.x * 0.5, 0.014, color.darkened(0.4), Vector3(0, -size.y / 2.0 + 0.05, -0.02), finish)
	handle.rotation.x = -0.12
	root.add_child(handle)
	return root
