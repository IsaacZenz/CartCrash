extends PartLook
## A piece of a tank: thick green plate with rivets, and track guards along the sides.

const TRACK := Color("2c2d2b")
const WHITE := Color("d9d8cc")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(Vector3(size.x * 0.8, size.y * 0.95, size.z), color, Vector3.ZERO, finish))
	root.add_child(Meshes.box(Vector3(0.5, 0.02, 0.5), color.darkened(0.2), Vector3(-0.2, size.y * 0.49, 0), finish))
	root.add_child(Meshes.ring(0.18, 0.03, color.darkened(0.4), Vector3(-0.2, size.y * 0.53, 0), finish))
	for side: float in [-1.0, 1.0]:
		var x := side * (size.x / 2.0 - 0.1)
		root.add_child(Meshes.box(Vector3(0.22, size.y * 0.45, size.z), color.darkened(0.15),
			Vector3(x, size.y * 0.27, 0), finish))
		for i in 5:
			var link := Vector3(x, -size.y * 0.2, (i - 2) * size.z * 0.2)
			root.add_child(Meshes.box(Vector3(0.19, size.y * 0.5, size.z * 0.16), TRACK, link, "metal", 0.02))
		for i in 6:
			var rivet := Vector3(side * size.x * 0.37, size.y * 0.48, (i - 2.5) * size.z * 0.16)
			root.add_child(Meshes.ball(0.018, color.darkened(0.35), rivet, finish))
	root.add_child(Meshes.box(Vector3(0.16, 0.012, 0.16), WHITE, Vector3(0.4, size.y * 0.49, 0.1), "paint", 0.003))
	root.add_child(Meshes.box(Vector3(0.16, 0.012, 0.16), WHITE, Vector3(0.4, size.y * 0.485, 0.1), "paint", 0.003))
	root.get_child(-1).rotation.y = PI / 4.0
	return root
