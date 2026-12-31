extends PartLook
## A concrete block with two holes.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var wall := 0.035
	for side: float in [-1.0, 1.0]:
		var long := Vector3(size.x, size.y, wall)
		root.add_child(Meshes.box(long, color, Vector3(0, 0, side * (size.z - wall) / 2.0), finish, 0.006))
	for x: float in [-1.0, 0.0, 1.0]:
		var across := Vector3(wall, size.y, size.z)
		root.add_child(Meshes.box(across, color.darkened(0.06), Vector3(x * (size.x - wall) / 2.0, 0, 0), finish, 0.006))
	return root
