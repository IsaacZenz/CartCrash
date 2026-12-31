extends PartLook
## A piece of an old car's frame: two rusty rails, cross beams and a patched floor plate.

const PATCH := Color("7f9aa3")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var floor_plate := Vector3(size.x * 0.94, size.y * 0.25, size.z)
	root.add_child(Meshes.box(floor_plate, color.lightened(0.08), Vector3(0, size.y * 0.32, 0), finish))
	root.add_child(Meshes.box(Vector3(0.5, 0.02, 0.42), PATCH, Vector3(0.38, size.y * 0.46, 0.18), finish))
	for x in [-0.23, 0.23]:
		for z in [-0.19, 0.19]:
			root.add_child(Meshes.ball(0.014, color.darkened(0.5), Vector3(0.38 + x, size.y * 0.5, 0.18 + z), finish))
	for side in [-1.0, 1.0]:
		var rail := Vector3(0.16, size.y, size.z + 0.01)
		root.add_child(Meshes.box(rail, color.darkened(0.3), Vector3(side * (size.x / 2.0 - 0.08), 0, 0), finish))
	for z in [-0.32, 0.32]:
		var beam := Vector3(size.x * 0.88, size.y * 0.55, 0.12)
		root.add_child(Meshes.box(beam, color.darkened(0.4), Vector3(0, -size.y * 0.18, z * size.z), finish))
	return root
