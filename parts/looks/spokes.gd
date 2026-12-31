extends PartLook
## A bicycle wheel: a thin tire, a shiny rim and wire spokes.

const STEEL := Color("b9bcbe")
const SPOKES := 9


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.y / 2.0
	root.add_child(Meshes.ring(radius, size.x * 0.6, color, Vector3.ZERO, finish))
	root.add_child(Meshes.ring(radius * 0.92, 0.022, STEEL, Vector3.ZERO, "metal"))
	root.add_child(Meshes.cylinder(0.035, size.x * 1.4, STEEL.darkened(0.3), Vector3.ZERO, -1.0, "metal"))
	for i in SPOKES:
		var spoke := Meshes.box(Vector3(radius * 1.8, 0.008, 0.008), STEEL, Vector3.ZERO, "metal", 0.002)
		spoke.rotation.y = PI * i / SPOKES
		root.add_child(spoke)
	root.rotation.z = PI / 2.0
	var holder := Node3D.new()
	holder.add_child(root)
	return holder
