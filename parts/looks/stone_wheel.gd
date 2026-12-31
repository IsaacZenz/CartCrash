extends PartLook
## A wheel cut out of rock, chipped around the edge, on a log for an axle.

const CHIPS := 7


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.y / 2.0
	var rock := Meshes.cylinder(radius, size.x, color, Vector3.ZERO, -1.0, finish)
	rock.mesh.radial_segments = 13
	root.add_child(rock)
	for side: float in [-1.0, 1.0]:
		var face := Vector3(0, side * size.x / 2.0, 0)
		var worn := Meshes.cylinder(radius * 0.8, 0.03, color.lightened(0.1), face, -1.0, finish)
		worn.mesh.radial_segments = 11
		root.add_child(worn)
		for i in CHIPS:
			var spot := Vector3(radius * (0.45 + 0.1 * (i % 3)), 0.012 * side, 0).rotated(Vector3.UP, TAU * i / CHIPS)
			root.add_child(blob(Vector3(0.09, 0.02, 0.06), color.darkened(0.25), face + spot, finish))
	root.add_child(Meshes.cylinder(radius * 0.2, size.x * 1.25, Color("7a5a3a"), Vector3.ZERO, -1.0, "bark"))
	return as_wheel(root)
