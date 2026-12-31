extends PartLook
## A whole couch, cushions to the front.

const LEG := Color("4a3220")
const PILLOW := Color("d9a43a")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var bottom := -size.y / 2.0
	root.add_child(Meshes.box(Vector3(size.x, size.y * 0.35, size.z * 0.95), color.darkened(0.15),
		Vector3(0, bottom + size.y * 0.235, 0), finish, 0.05))
	root.add_child(Meshes.box(Vector3(size.x * 0.96, size.y * 0.88, size.z * 0.3), color,
		Vector3(0, size.y * 0.06, size.z * 0.34), finish, 0.08))
	for side: float in [-1.0, 1.0]:
		var x := side * (size.x / 2.0 - 0.1)
		root.add_child(Meshes.box(Vector3(0.2, size.y * 0.65, size.z), color.darkened(0.06),
			Vector3(x, -size.y * 0.1, 0), finish, 0.08))
		for z: float in [-0.4, 0.4]:
			root.add_child(Meshes.cylinder(0.025, 0.08, LEG, Vector3(x, bottom + 0.04, z * size.z), 0.035, "wood"))
	var wide := (size.x - 0.4) / 3.0
	for i in 3:
		var x := (i - 1) * wide
		root.add_child(Meshes.box(Vector3(wide * 0.97, size.y * 0.24, size.z * 0.7), color.lightened(0.06),
			Vector3(x, -size.y * 0.02, -size.z * 0.12), finish, 0.05))
		root.add_child(Meshes.box(Vector3(wide * 0.95, size.y * 0.42, size.z * 0.16), color.lightened(0.04),
			Vector3(x, size.y * 0.24, size.z * 0.15), finish, 0.05))
	var pillow := Meshes.box(Vector3(0.28, 0.28, 0.1), PILLOW, Vector3(-size.x * 0.3, size.y * 0.2, 0), finish, 0.045)
	pillow.rotation = Vector3(0.3, 0.3, 0.4)
	root.add_child(pillow)
	return root
