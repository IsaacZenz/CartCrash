extends PartLook
## A flat round plate, like a trash can lid or a sign.


static func build(size: Vector3, color: Color) -> Node3D:
	var root := Node3D.new()
	var disc := Meshes.cylinder(size.x / 2.0, size.z, color)
	disc.rotation.x = PI / 2.0
	root.add_child(disc)
	root.add_child(Meshes.ball(0.09, color.darkened(0.3), Vector3(0, 0, -0.05)))
	return root
