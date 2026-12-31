extends PartLook
## A round saw blade, standing on its edge.

const TEETH := 20


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.y / 2.0
	root.add_child(Meshes.cylinder(radius * 0.9, size.x * 0.5, color, Vector3.ZERO, -1.0, finish))
	root.add_child(Meshes.cylinder(radius * 0.2, size.x, color.darkened(0.5), Vector3.ZERO, -1.0, finish))
	for i in TEETH:
		var tooth := Meshes.box(Vector3(radius * 0.2, size.x * 0.5, radius * 0.14), color.lightened(0.15),
			Vector3(radius * 0.88, 0, 0).rotated(Vector3.UP, TAU * i / TEETH), finish, 0.002)
		tooth.rotation.y = TAU * i / TEETH + 0.6
		root.add_child(tooth)
	root.rotation.z = PI / 2.0
	var holder := Node3D.new()
	holder.add_child(root)
	return holder
