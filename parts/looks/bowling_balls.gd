extends PartLook
## Three bowling balls in a wooden rack.

const BALLS: Array[Color] = [Color("2a3f8f"), Color("8f1f35"), Color("20785a")]


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.y * 0.42
	var bottom := -size.y / 2.0
	for side: float in [-1.0, 1.0]:
		root.add_child(Meshes.box(Vector3(size.x, 0.09, 0.05), color,
			Vector3(0, bottom + 0.05, side * size.z * 0.42), finish))
		root.add_child(Meshes.box(Vector3(0.04, 0.16, size.z), color,
			Vector3(side * (size.x / 2.0 - 0.02), bottom + 0.08, 0), finish))
	for i in 3:
		var middle := Vector3((i - 1) * radius * 2.02, bottom + radius + 0.02, 0)
		root.add_child(Meshes.ball(radius, BALLS[i], middle, "ceramic"))
		for hole: Vector3 in [Vector3(-0.2, 1, -0.3), Vector3(0.2, 1, -0.3), Vector3(0, 1, 0.15)]:
			root.add_child(Meshes.ball(0.014, Color.BLACK, middle + hole.normalized() * radius))
	return root
