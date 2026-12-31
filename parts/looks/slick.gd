extends PartLook
## A fat racing tire without tread, on a small yellow rim.

const RIM := Color("e3b02c")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.y / 2.0
	var tire := Meshes.ring(radius, radius * 0.5, color, Vector3.ZERO, finish)
	tire.scale.y = size.x / (radius * 0.5)
	root.add_child(tire)
	root.add_child(Meshes.cylinder(radius * 0.58, size.x * 0.8, RIM, Vector3.ZERO, -1.0, "paint"))
	root.add_child(Meshes.cylinder(radius * 0.18, size.x * 0.95, RIM.darkened(0.6), Vector3.ZERO, -1.0, "metal"))
	for i in 3:
		var hole := Vector3(radius * 0.38, 0, 0).rotated(Vector3.UP, TAU * i / 3.0)
		root.add_child(Meshes.cylinder(radius * 0.12, size.x * 0.84, RIM.darkened(0.75), hole))
	return as_wheel(root)
