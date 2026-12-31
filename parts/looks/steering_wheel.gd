extends PartLook
## A steering wheel from a junk car: a thin ring with three spokes.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var wheel := Node3D.new()
	wheel.add_child(Meshes.ring(size.x * 0.45, 0.032, color, Vector3.ZERO, finish))
	wheel.add_child(Meshes.cylinder(0.05, 0.04, SteeringColumn.IRON, Vector3.ZERO, -1.0, "metal"))
	for i in 3:
		var turn := TAU * i / 3.0 + PI / 6.0
		var spoke := Meshes.box(Vector3(size.x * 0.4, 0.015, 0.03), SteeringColumn.IRON, Vector3.ZERO, "metal")
		spoke.position = Vector3(size.x * 0.21, 0, 0).rotated(Vector3.UP, turn)
		spoke.rotation.y = turn
		wheel.add_child(spoke)
	return SteeringColumn.make(size, wheel)
