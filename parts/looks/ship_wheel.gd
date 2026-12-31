extends PartLook
## The wheel of an old sailing ship, with a handle on every spoke.

const BRASS := Color("c9a14a")
const SPOKES := 8


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var wheel := Node3D.new()
	var radius := size.x * 0.36
	wheel.add_child(Meshes.ring(radius, 0.045, color, Vector3.ZERO, finish))
	wheel.add_child(Meshes.ring(radius * 0.9, 0.012, BRASS, Vector3(0, 0.02, 0), "gold"))
	wheel.add_child(Meshes.cylinder(0.05, 0.05, BRASS, Vector3.ZERO, -1.0, "gold"))
	for i in SPOKES:
		var way := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / SPOKES)
		wheel.add_child(bar(way * 0.03, way * radius, 0.012, color.darkened(0.15), finish))
		wheel.add_child(bar(way * radius, way * size.x * 0.52, 0.012, color.lightened(0.1), finish, 0.02))
	return SteeringColumn.make(size, wheel)
