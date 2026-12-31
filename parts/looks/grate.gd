extends PartLook
## A steel floor made of thin bars, in a frame.

const BARS := 16


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	for side: float in [-1.0, 1.0]:
		var long := Vector3(size.x, size.y, 0.06)
		root.add_child(Meshes.box(long, color.darkened(0.25), Vector3(0, 0, side * (size.z / 2.0 - 0.03)), finish))
		var short := Vector3(0.06, size.y, size.z)
		root.add_child(Meshes.box(short, color.darkened(0.25), Vector3(side * (size.x / 2.0 - 0.03), 0, 0), finish))
	for i in BARS:
		var x := (i - (BARS - 1) / 2.0) * (size.x - 0.12) / BARS
		root.add_child(Meshes.box(Vector3(0.022, size.y * 0.7, size.z - 0.08), color, Vector3(x, 0, 0), finish, 0.004))
	for z: float in [-0.25, 0.0, 0.25]:
		root.add_child(Meshes.box(Vector3(size.x - 0.08, size.y * 0.35, 0.03), color, Vector3(0, 0, z * size.z),
			finish, 0.004))
	return root
