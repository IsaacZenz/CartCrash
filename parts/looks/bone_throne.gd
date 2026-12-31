extends PartLook
## A throne made of bones, with a skull on each arm.

const CUSHION := Color("6d1f2a")
const RAYS := 5


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var top := size.y / 2.0
	var side_x := size.x / 2.0 - 0.05
	var deep := size.z / 2.0 - 0.05
	root.add_child(Meshes.box(Vector3(size.x * 0.8, 0.08, size.z * 0.9), CUSHION, Vector3(0, top - 0.04, 0),
		"fabric", 0.035))
	for side: float in [-1.0, 1.0]:
		for z: float in [-deep, deep]:
			_bone(root, Vector3(side * side_x, -top + 0.03, z), Vector3(side * side_x, top, z), color, finish)
		var rest := top + 0.16
		_bone(root, Vector3(side * side_x, rest, -deep), Vector3(side * side_x, rest, deep), color, finish)
		_bone(root, Vector3(side * side_x, top, -deep), Vector3(side * side_x, rest, -deep), color, finish)
		_skull(root, Vector3(side * side_x, rest + 0.07, -deep), color, finish)
	for z: float in [-deep, deep]:
		_bone(root, Vector3(-side_x, 0.02, z), Vector3(side_x, 0.02, z), color.darkened(0.1), finish)
	for i in RAYS:
		var share := i / (RAYS - 1.0) * 2.0 - 1.0
		var high := top + 0.95 - 0.35 * absf(share)
		_bone(root, Vector3(share * 0.2, top, deep), Vector3(share * 0.38, high, deep + 0.08), color, finish)
	_bone(root, Vector3(-0.28, top + 0.36, deep + 0.03), Vector3(0.28, top + 0.36, deep + 0.03), color, finish)
	return root


static func _bone(root: Node3D, from: Vector3, to: Vector3, color: Color, finish: String) -> void:
	root.add_child(bar(from, to, 0.025, color, finish))
	for end: Vector3 in [from, to]:
		root.add_child(Meshes.ball(0.04, color.lightened(0.1), end, finish))


static func _skull(root: Node3D, at: Vector3, color: Color, finish: String) -> void:
	root.add_child(Meshes.ball(0.075, color, at, finish))
	root.add_child(Meshes.box(Vector3(0.08, 0.06, 0.07), color.darkened(0.08), at + Vector3(0, -0.055, -0.03), finish))
	for x: float in [-0.028, 0.028]:
		root.add_child(Meshes.ball(0.02, Color("1d1a17"), at + Vector3(x, 0.0, -0.065)))
