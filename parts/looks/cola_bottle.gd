extends PartLook
## A bottle of cola lying on its front, neck to the back.

const LABEL := Color("c4231d")
const FOAM := Color("e9d8bf")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var bottle := Node3D.new()
	var radius := size.x / 2.0
	var long := size.z * 0.58
	var middle := -size.z / 2.0 + long / 2.0
	bottle.add_child(Meshes.cylinder(radius, long, color, Vector3(0, middle, 0), -1.0, finish))
	bottle.add_child(Meshes.cylinder(radius * 1.02, long * 0.45, LABEL, Vector3(0, middle, 0), -1.0, "paint"))
	bottle.add_child(Meshes.cylinder(radius * 1.03, long * 0.09, Color.WHITE, Vector3(0, middle, 0), -1.0, "paint"))
	var shoulder := middle + long / 2.0
	bottle.add_child(Meshes.cylinder(radius, size.z * 0.24, color, Vector3(0, shoulder + size.z * 0.12, 0), 0.03, finish))
	bottle.add_child(Meshes.cylinder(0.03, size.z * 0.18, color, Vector3(0, size.z / 2.0 - size.z * 0.09, 0),
		-1.0, finish))
	bottle.add_child(Meshes.ring(0.045, 0.02, LABEL, Vector3(0, size.z / 2.0 - 0.03, 0), "plain"))
	bottle.add_child(blob(Vector3(0.05, 0.05, 0.05), FOAM, Vector3(0, size.z / 2.0, 0)))
	return _held(lay_down(bottle))


static func _held(node: Node3D) -> Node3D:
	var holder := Node3D.new()
	holder.add_child(node)
	return holder
