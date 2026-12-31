extends PartLook
## Two big curved tusks on a plate of bone, pointing along -Z.

const PIECES := 6


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var plate := Vector3(size.x * 0.8, size.y * 0.4, 0.1)
	root.add_child(Meshes.box(plate, color.darkened(0.25), Vector3(0, -size.y * 0.25, size.z / 2.0 - 0.05), finish))
	for side: float in [-1.0, 1.0]:
		var before := Vector3(side * size.x * 0.25, -size.y * 0.25, size.z / 2.0 - 0.08)
		for i in PIECES:
			var share := float(i + 1) / PIECES
			var out := side * size.x * (0.25 + 0.2 * sin(share * PI))
			var next := Vector3(out, size.y * (-0.25 + 0.72 * share * share), size.z * (0.41 - 0.9 * share))
			var thick := lerpf(0.075, 0.012, float(i) / PIECES)
			var piece := Meshes.cylinder(
				thick, before.distance_to(next) + 0.02, color, before.lerp(next, 0.5), lerpf(0.075, 0.012, share), finish)
			piece.basis = Basis(Quaternion(Vector3.UP, (next - before).normalized()))
			root.add_child(piece)
			before = next
	return root
