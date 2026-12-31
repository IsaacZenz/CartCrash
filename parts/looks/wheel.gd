extends PartLook
## A rubber tire on a steel rim, with holes in the rim so you can see it spin.

const STEEL := Color("a8a49c")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.y / 2.0
	var tire := Meshes.ring(radius, radius * 0.4, color, Vector3.ZERO, finish)
	tire.scale.y = size.x / (radius * 0.4)
	root.add_child(tire)
	root.add_child(Meshes.cylinder(radius * 0.7, size.x * 0.45, STEEL, Vector3.ZERO, -1.0, "metal"))
	root.add_child(Meshes.cylinder(radius * 0.2, size.x * 1.05, STEEL.darkened(0.3), Vector3.ZERO, -1.0, "metal"))
	for i in 5:
		var hole := Vector3(radius * 0.45, 0, 0).rotated(Vector3.UP, TAU * i / 5.0)
		root.add_child(Meshes.cylinder(radius * 0.12, size.x * 0.5, Color("1c1b1a"), hole))
	root.rotation.z = PI / 2.0
	var holder := Node3D.new()
	holder.add_child(root)
	return holder
