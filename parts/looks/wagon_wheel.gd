extends PartLook
## A wooden wheel with spokes and an iron band.

const IRON := Color("5c5a58")
const SPOKES := 4


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.y / 2.0
	var rim := Meshes.ring(radius * 0.97, radius * 0.24, color, Vector3.ZERO, finish)
	rim.scale.y = size.x * 0.7 / (radius * 0.24)
	root.add_child(rim)
	var band := Meshes.ring(radius, radius * 0.06, IRON, Vector3.ZERO, "metal")
	band.scale.y = size.x * 0.6 / (radius * 0.06)
	root.add_child(band)
	root.add_child(Meshes.cylinder(radius * 0.24, size.x, color.darkened(0.2), Vector3.ZERO, -1.0, finish))
	for i in SPOKES:
		var spoke := Meshes.box(Vector3(radius * 1.7, 0.045, 0.06), color.darkened(0.1), Vector3.ZERO, finish)
		spoke.rotation.y = PI * i / SPOKES
		root.add_child(spoke)
	root.rotation.z = PI / 2.0
	var holder := Node3D.new()
	holder.add_child(root)
	return holder
