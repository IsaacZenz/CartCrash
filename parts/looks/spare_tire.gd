extends PartLook
## A stack of two old tires, tied together with rope.

const ROPE := Color("b39a6e")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x / 2.0
	for end in [-1.0, 1.0]:
		var tire := Meshes.ring(radius * (0.97 + 0.03 * end), radius * 0.42, color, Vector3(0, 0, end * size.z / 4.0), finish)
		tire.scale.y = size.z / 2.0 / (radius * 0.42)
		root.add_child(lay_down(tire))
	for x in [-1.0, 1.0]:
		var at := Vector3(x * radius * 0.79, 0, 0)
		root.add_child(Meshes.box(Vector3(radius * 0.48, 0.05, size.z * 1.05), ROPE, at, "fabric", 0.02))
	return root
