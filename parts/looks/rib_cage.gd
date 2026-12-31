extends PartLook
## A wall of curved ribs on a backbone. It bulges out along -Z.

const RIBS := 6
const PIECES := 5


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	for i in RIBS + 1:
		var knob := Meshes.ball(0.055, color.darkened(0.12), Vector3(0, size.y * (float(i) / RIBS - 0.5) * 0.92, 0), finish)
		knob.position.z = -size.z / 2.0 + 0.05
		root.add_child(knob)
	for i in RIBS:
		var y := size.y * ((i + 0.5) / RIBS - 0.5) * 0.92
		var wide := size.x / 2.0 * (0.75 + 0.25 * sin(PI * (i + 0.5) / RIBS))
		for side: float in [-1.0, 1.0]:
			var before := Vector3(0, y, -size.z / 2.0 + 0.05)
			for step in PIECES:
				var turn := PI / 2.0 * (step + 1) / PIECES
				var next := Vector3(side * wide * sin(turn), y - 0.05 * sin(turn), size.z * (0.4 - 0.75 * cos(turn)))
				var rib := Meshes.cylinder(0.027, before.distance_to(next) + 0.02, color, before.lerp(next, 0.5), -1.0, finish)
				rib.basis = Basis(Quaternion(Vector3.UP, (next - before).normalized()))
				root.add_child(rib)
				before = next
	return root
