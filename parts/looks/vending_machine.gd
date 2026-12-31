extends PartLook
## A vending machine with rows of snacks behind glass.

const GLASS := Color("22333a")
const SNACKS: Array[Color] = [Color("f0b429"), Color("3f8fd2"), Color("e2552f"), Color("6cb544"), Color("d35fa8")]


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var front := -size.z / 2.0
	root.add_child(Meshes.box(size - Vector3(0, 0, 0.03), color, Vector3(0, 0, 0.015), finish, 0.03))
	var window := Vector3(-size.x * 0.1, size.y * 0.12, front)
	root.add_child(Meshes.box(Vector3(size.x * 0.68, size.y * 0.64, 0.03), GLASS, window, "ceramic"))
	for row in 4:
		var y := window.y + (1.5 - row) * size.y * 0.155
		root.add_child(Meshes.box(Vector3(size.x * 0.66, 0.015, 0.04), Color("d7dadc"),
			Vector3(window.x, y - 0.085, front - 0.01), "metal"))
		for i in 5:
			var snack := Vector3(window.x + (i - 2) * size.x * 0.125, y - 0.005, front - 0.012)
			root.add_child(Meshes.box(Vector3(0.075, 0.14, 0.03), SNACKS[(row * 2 + i) % SNACKS.size()], snack, "paint"))
	root.add_child(Meshes.box(Vector3(size.x * 0.6, 0.18, 0.04), Color("1b1c1e"),
		Vector3(window.x, -size.y * 0.35, front)))
	var side := size.x * 0.37
	root.add_child(Meshes.box(Vector3(0.12, 0.2, 0.03), Color("2a2c2f"), Vector3(side, 0.2, front)))
	for i in 9:
		var at := Vector3(side + (i % 3 - 1) * 0.034, 0.23 - (i / 3) * 0.035, front - 0.018)
		root.add_child(Meshes.box(Vector3(0.024, 0.024, 0.012), Color("e8e8e2"), at, "plain", 0.003))
	root.add_child(Meshes.box(Vector3(size.x * 0.9, 0.12, 0.03), Color("f1e9d4"),
		Vector3(0, size.y * 0.46 - 0.02, front), finish))
	return root
