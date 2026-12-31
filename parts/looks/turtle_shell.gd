extends PartLook
## The shell of a huge turtle, hollow side to the back.

const RIM := Color("b7a55e")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(_dome(size, color.darkened(0.45), 0.0, finish))
	for i in 7:
		var spot := Vector2.ZERO if i == 6 else Vector2.RIGHT.rotated(TAU * i / 6.0) * 0.3
		var at := Vector3(spot.x * size.x, spot.y * size.y, -size.z * (0.36 if i == 6 else 0.17))
		var plate := lay_down(Meshes.cylinder(size.x * 0.15, 0.09, color, at, size.x * 0.105, finish))
		plate.mesh.radial_segments = 6
		plate.basis = Basis(Quaternion(Vector3.UP, Vector3(spot.x * 1.8, spot.y * 1.8, -1.0).normalized()))
		root.add_child(plate)
	for i in 14:
		var way := Vector2.RIGHT.rotated(TAU * i / 14.0)
		var at := Vector3(way.x * size.x * 0.46, way.y * size.y * 0.46, size.z * 0.08)
		root.add_child(blob(Vector3(0.14, 0.14, 0.12), RIM, at, finish))
	return root


static func _dome(size: Vector3, color: Color, z: float, finish: String) -> Node3D:
	return blob(Vector3(size.x * 0.94, size.y * 0.94, size.z * 0.85), color, Vector3(0, 0, z), finish)
