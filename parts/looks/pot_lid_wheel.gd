extends PartLook
## The lid of a cooking pot, nailed to a post by its middle.

const KNOB := Color("262422")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var lid := Node3D.new()
	var radius := size.x * 0.4
	lid.add_child(Meshes.cylinder(radius, 0.012, color, Vector3.ZERO, -1.0, finish))
	lid.add_child(Meshes.cylinder(radius * 0.8, 0.025, color, Vector3(0, 0.015, 0), radius * 0.45, finish))
	lid.add_child(Meshes.ring(radius, 0.018, color.darkened(0.25), Vector3.ZERO, finish))
	lid.add_child(Meshes.cylinder(0.018, 0.035, color.darkened(0.4), Vector3(0, 0.04, 0), -1.0, finish))
	lid.add_child(Meshes.cylinder(0.035, 0.022, KNOB, Vector3(0, 0.065, 0), -1.0, "plain"))
	return SteeringColumn.make(size, lid)
