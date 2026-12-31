extends PartLook
## A jukebox with a round top and glowing tubes.

const TUBES: Array[Color] = [Color("ff8a2a"), Color("ffe066"), Color("5fd08a")]


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x / 2.0
	var shoulder := size.y / 2.0 - radius
	var low := size.y - radius
	var front := -size.z / 2.0
	root.add_child(Meshes.box(Vector3(size.x, low, size.z), color, Vector3(0, shoulder - low / 2.0, 0), finish, 0.02))
	root.add_child(lay_down(Meshes.cylinder(radius, size.z, color, Vector3(0, shoulder, 0), -1.0, finish)))
	for i in TUBES.size():
		var out := radius * (0.9 - 0.13 * i)
		var arch := lay_down(Meshes.ring(out, 0.045, TUBES[i], Vector3(0, shoulder, front), "ceramic"))
		root.add_child(arch)
		for side: float in [-1.0, 1.0]:
			var x := side * (out - 0.022)
			root.add_child(bar(Vector3(x, -size.y * 0.3, front), Vector3(x, shoulder, front), 0.022, TUBES[i], "ceramic"))
	root.add_child(Meshes.box(Vector3(size.x * 0.5, size.y * 0.3, 0.05), Color("f0dfae"),
		Vector3(0, shoulder - 0.08, front - 0.005), "ceramic"))
	root.add_child(lay_down(Meshes.cylinder(0.13, 0.07, Color("17171a"),
		Vector3(0, shoulder - 0.05, front - 0.005), -1.0, "ceramic")))
	root.add_child(lay_down(Meshes.cylinder(0.04, 0.08, TUBES[0], Vector3(0, shoulder - 0.05, front - 0.005))))
	for i in 6:
		root.add_child(Meshes.box(Vector3(0.05, 0.025, 0.05), Color("eeeae0"),
			Vector3((i - 2.5) * 0.07, -0.07, front - 0.02)))
	root.add_child(Meshes.box(Vector3(size.x * 0.5, size.y * 0.24, 0.03), Color("caa552"),
		Vector3(0, -size.y * 0.27, front - 0.005), "gold"))
	return root
