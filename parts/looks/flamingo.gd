extends PartLook
## A pink plastic flamingo on one wire leg.

const LEG := Color("8f9498")
const BEAK := Color("26211e")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var bottom := -size.y / 2.0
	var body := Vector3(0, size.y * 0.02, 0.06)
	root.add_child(Meshes.cylinder(0.09, 0.03, Color("6d8f4a"), Vector3(0, bottom + 0.015, 0.05)))
	root.add_child(bar(Vector3(0, bottom, 0.05), body, 0.012, LEG, "metal"))
	root.add_child(blob(Vector3(0.24, 0.24, 0.42), color, body, finish))
	root.add_child(bar(body + Vector3(0, 0.03, 0.12), body + Vector3(0, 0.08, 0.29), 0.07, color.darkened(0.12),
		finish, 0.01))
	for side: float in [-1.0, 1.0]:
		root.add_child(blob(Vector3(0.06, 0.17, 0.3), color.darkened(0.1), body + Vector3(side * 0.11, 0.01, 0.03), finish))
	var neck: Array[Vector3] = [
		body + Vector3(0, 0.03, -0.16), Vector3(0, 0.18, -0.2), Vector3(0, 0.29, -0.1),
		Vector3(0, 0.38, -0.12), Vector3(0, 0.4, -0.2)]
	for i in neck.size() - 1:
		root.add_child(bar(neck[i], neck[i + 1], 0.035, color, finish))
		root.add_child(Meshes.ball(0.036, color, neck[i], finish))
	root.add_child(Meshes.ball(0.055, color, neck[-1], finish))
	root.add_child(bar(neck[-1] + Vector3(0, 0, -0.03), neck[-1] + Vector3(0, -0.08, -0.11), 0.03, BEAK, finish, 0.008))
	for x: float in [-0.05, 0.05]:
		root.add_child(Meshes.ball(0.011, Color.BLACK, neck[-1] + Vector3(x, 0.015, -0.015)))
	return root
