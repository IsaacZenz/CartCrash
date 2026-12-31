extends PartLook
## A worn living room chair with fat arms, a footrest and a lever.

const BACK := 0.66
const LEVER := Color("a9adb0")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var top := size.y / 2.0
	var low := size.y * 0.6
	root.add_child(Meshes.box(Vector3(size.x * 0.96, low, size.z), color.darkened(0.2),
		Vector3(0, low / 2.0 - top, 0), finish, 0.04))
	var cushion := Vector3(size.x * 0.62, size.y * 0.45, size.z * 0.95)
	root.add_child(Meshes.box(cushion, color, Vector3(0, top - cushion.y / 2.0, -0.02), finish, 0.07))
	for side: float in [-1.0, 1.0]:
		var x := side * (size.x / 2.0 - 0.075)
		root.add_child(Meshes.box(Vector3(0.15, 0.36, size.z * 0.95), color.darkened(0.1),
			Vector3(x, top - 0.04, 0), finish, 0.06))
	var back := Node3D.new()
	back.position = Vector3(0, top - 0.05, size.z / 2.0 - 0.07)
	back.rotation.x = 0.16
	for i in 3:
		var roll := Vector3(size.x * 0.75, BACK / 3.0, 0.17)
		back.add_child(Meshes.box(roll, color.lightened(0.03 * i), Vector3(0, (i + 0.5) * BACK / 3.0, 0), finish, 0.07))
	root.add_child(back)
	var rest := Meshes.box(Vector3(size.x * 0.6, 0.08, 0.2), color, Vector3(0, -0.02, -size.z / 2.0 - 0.09), finish, 0.035)
	rest.rotation.x = -0.35
	root.add_child(rest)
	var knob := Vector3(size.x / 2.0 + 0.02, 0.0, -0.1)
	root.add_child(bar(knob, knob + Vector3(0.02, 0.17, -0.08), 0.012, LEVER, "metal"))
	root.add_child(Meshes.ball(0.025, Color("222222"), knob + Vector3(0.02, 0.17, -0.08)))
	return root
