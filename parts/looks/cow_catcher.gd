extends PartLook
## The slanted grille from the front of an old train.

const BRASS := Color("b98a3e")
const BARS := 6


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var low := -size.y / 2.0 + 0.04
	var high := size.y / 2.0 - 0.05
	var back := size.z / 2.0 - 0.05
	var tip := Vector3(0, low, -size.z / 2.0 + 0.05)
	root.add_child(Meshes.box(Vector3(size.x, 0.1, 0.1), color.darkened(0.2), Vector3(0, high, back), finish, 0.02))
	for side: float in [-1.0, 1.0]:
		var corner := Vector3(side * size.x / 2.0 * 0.96, low, back)
		root.add_child(bar(tip, corner, 0.045, BRASS, "metal"))
		for i in BARS:
			var share := (i + 0.3) / BARS
			var top := Vector3(corner.x * share * 0.95, high, back - 0.02)
			root.add_child(bar(tip.lerp(corner, share), top, 0.028, color, finish))
	root.add_child(Meshes.ball(0.06, BRASS, tip, "metal"))
	return root
