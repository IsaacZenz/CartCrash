extends PartLook
## A tree trunk with cut ends and two iron bands.

const CUT := Color("d9b483")
const IRON := Color("5c5a58")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x / 2.0
	root.add_child(lay_down(Meshes.cylinder(radius, size.z, color, Vector3.ZERO, radius * 0.94, finish)))
	root.add_child(lay_down(Meshes.cylinder(radius * 0.88, size.z + 0.02, CUT, Vector3.ZERO, -1.0, "wood")))
	for z in [-0.32, 0.3]:
		root.add_child(lay_down(Meshes.cylinder(radius * 1.04, 0.07, IRON, Vector3(0, 0, z * size.z), -1.0, "metal")))
	return root
