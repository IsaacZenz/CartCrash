extends PartLook
## The skull of a dragon. It looks to the back, because that is where the fire goes.

const GLOW := Color("ff6a1f")
const HORN := Color("5d4a38")
const TEETH := 5


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var skull := Node3D.new()
	skull.add_child(blob(Vector3(0.52, 0.4, 0.46), color, Vector3(0, 0.05, 0.2), finish))
	skull.add_child(Meshes.box(Vector3(0.34, 0.17, 0.55), color, Vector3(0, 0.04, -0.15), finish, 0.06))
	skull.add_child(Meshes.box(Vector3(0.28, 0.07, 0.52), color.darkened(0.1), Vector3(0, -0.2, -0.1), finish, 0.03))
	skull.get_child(-1).rotation.x = 0.18
	skull.add_child(blob(Vector3(0.2, 0.12, 0.4), GLOW, Vector3(0, -0.09, -0.08)))
	for side: float in [-1.0, 1.0]:
		skull.add_child(blob(Vector3(0.1, 0.13, 0.15), Color("1c1512"), Vector3(side * 0.2, 0.09, 0.06)))
		skull.add_child(Meshes.ball(0.025, GLOW, Vector3(side * 0.235, 0.09, 0.03)))
		skull.add_child(Meshes.ball(0.025, Color("1c1512"), Vector3(side * 0.08, 0.1, -0.42)))
		var root := Vector3(side * 0.17, 0.18, 0.25)
		var bend := Vector3(side * 0.3, 0.3, 0.38)
		skull.add_child(bar(root, bend, 0.06, HORN, finish, 0.045))
		skull.add_child(bar(bend, Vector3(side * 0.32, 0.42, 0.55), 0.045, HORN, finish, 0.005))
		for i in TEETH:
			var z := -0.4 + 0.1 * i
			var tooth := Vector3(side * 0.14, -0.02, z)
			skull.add_child(bar(tooth, tooth + Vector3(side * 0.01, -0.1, 0), 0.022, color.lightened(0.3), finish, 0.002))
	skull.scale = Vector3.ONE * size.z / 0.95
	skull.rotation.y = PI
	var holder := Node3D.new()
	holder.add_child(skull)
	return holder
