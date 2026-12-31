extends PartLook
## A steering wheel from a junk car, on a slanted column.

const COLUMN := Color("56585a")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var tilt := 0.6
	var hub := Vector3(0, size.y * 0.3, size.z * 0.12)
	var foot := Vector3(0, -size.y / 2.0, -size.z * 0.42)
	var column := Meshes.cylinder(0.03, hub.distance_to(foot), COLUMN, (hub + foot) / 2.0, -1.0, "metal")
	column.rotation.x = atan2(hub.z - foot.z, hub.y - foot.y)
	root.add_child(column)
	var wheel := Node3D.new()
	wheel.position = hub
	wheel.rotation.x = tilt
	wheel.add_child(Meshes.ring(size.x / 2.0, 0.035, color, Vector3.ZERO, finish))
	wheel.add_child(Meshes.cylinder(0.05, 0.04, COLUMN, Vector3.ZERO, -1.0, "metal"))
	for turn in [0.0, TAU / 3.0, TAU * 2.0 / 3.0]:
		var spoke := Meshes.box(Vector3(size.x * 0.45, 0.015, 0.03), COLUMN, Vector3.ZERO, "metal")
		spoke.position = Vector3(size.x * 0.23, 0, 0).rotated(Vector3.UP, turn + PI / 6.0)
		spoke.rotation.y = turn + PI / 6.0
		wheel.add_child(spoke)
	root.add_child(wheel)
	return root
