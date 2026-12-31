extends PartLook
## A sink plunger on the steering post. You hold the rubber end.

const STICK := Color("c79a62")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var plunger := Node3D.new()
	var radius := size.x * 0.3
	plunger.add_child(Meshes.cylinder(radius, 0.09, color, Vector3(0, 0.12, 0), radius * 0.45, finish))
	plunger.add_child(Meshes.ring(radius * 1.04, 0.03, color.darkened(0.2), Vector3(0, 0.08, 0), finish))
	plunger.add_child(Meshes.cylinder(radius * 0.4, 0.05, color, Vector3(0, 0.18, 0), radius * 0.2, finish))
	plunger.add_child(Meshes.cylinder(0.02, 0.2, STICK, Vector3.ZERO, -1.0, "wood"))
	return SteeringColumn.make(size, plunger)
