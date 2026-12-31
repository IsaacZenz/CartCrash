extends PartLook
## An upright piano. The keys are on the front.

const KEYS := 21
const IVORY := Color("f0ead8")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var bottom := -size.y / 2.0
	var deep := size.z * 0.55
	var back := size.z / 2.0 - deep / 2.0
	root.add_child(Meshes.box(Vector3(size.x, size.y - 0.06, deep), color, Vector3(0, 0, back), finish, 0.02))
	root.add_child(Meshes.box(Vector3(size.x + 0.04, 0.05, deep + 0.05), color.lightened(0.08),
		Vector3(0, size.y / 2.0 - 0.025, back), finish))
	var front := -size.z / 2.0
	var shelf := bottom + size.y * 0.55
	root.add_child(Meshes.box(Vector3(size.x, 0.09, size.z * 0.5), color,
		Vector3(0, shelf, front + size.z * 0.25), finish))
	for side: float in [-1.0, 1.0]:
		var x := side * (size.x / 2.0 - 0.04)
		root.add_child(Meshes.box(Vector3(0.07, size.y * 0.55, 0.07), color.darkened(0.15),
			Vector3(x, bottom + size.y * 0.275, front + 0.05), finish))
		root.add_child(Meshes.box(Vector3(0.07, 0.14, size.z * 0.42), color,
			Vector3(x, shelf + 0.08, front + size.z * 0.22), finish))
	var wide := (size.x - 0.18) / KEYS
	for i in KEYS:
		var x := (i - (KEYS - 1) / 2.0) * wide
		root.add_child(Meshes.box(Vector3(wide - 0.006, 0.03, 0.2), IVORY, Vector3(x, shelf + 0.06, front + 0.13),
			"ceramic", 0.003))
		if i % 7 not in [2, 6] and i < KEYS - 1:
			root.add_child(Meshes.box(Vector3(wide * 0.5, 0.03, 0.12), Color("151515"),
				Vector3(x + wide / 2.0, shelf + 0.08, front + 0.17), "ceramic", 0.003))
	root.add_child(Meshes.box(Vector3(size.x * 0.4, 0.24, 0.015), IVORY,
		Vector3(0, shelf + 0.27, back - deep / 2.0 - 0.03), "plain", 0.003))
	return root
