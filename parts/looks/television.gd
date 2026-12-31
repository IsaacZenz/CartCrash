extends PartLook
## A fat old television in a wooden case, showing nothing in particular.

const GLASS := Color("6f8f8a")
const KNOB := Color("c3b79a")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var front := -size.z / 2.0
	root.add_child(Meshes.box(size, color, Vector3.ZERO, finish, 0.03))
	var screen := Vector3(-size.x * 0.11, 0.0, front)
	root.add_child(Meshes.box(Vector3(size.x * 0.7, size.y * 0.8, 0.03), Color("25231f"), screen, "plain", 0.02))
	root.add_child(Meshes.box(Vector3(size.x * 0.62, size.y * 0.68, 0.05), GLASS, screen, "ceramic", 0.024))
	for i in 5:
		var line := Vector3(size.x * (0.5 - 0.07 * (i % 3)), 0.012, 0.01)
		root.add_child(Meshes.box(line, GLASS.lightened(0.4), screen + Vector3(0, (i - 2) * 0.07, -0.025), "plain", 0.003))
	for i in 2:
		var knob := Vector3(size.x * 0.38, 0.15 - 0.12 * i, front - 0.015)
		root.add_child(lay_down(Meshes.cylinder(0.035, 0.04, KNOB, knob, -1.0, "metal")))
	for i in 4:
		root.add_child(Meshes.box(Vector3(0.1, 0.01, 0.015), Color("25231f"),
			Vector3(size.x * 0.38, -0.08 - 0.03 * i, front)))
	for side: float in [-1.0, 1.0]:
		var foot := Vector3(0, size.y / 2.0, 0.05)
		root.add_child(bar(foot, foot + Vector3(side * 0.2, 0.3, 0), 0.007, KNOB, "metal"))
		root.add_child(Meshes.ball(0.014, KNOB, foot + Vector3(side * 0.2, 0.3, 0), "metal"))
	return root
