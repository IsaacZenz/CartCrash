extends PartLook
## A wire cage. The parts named Bird and Door change when it opens, see CartPart.

const WOOD := Color("9c7447")
const WIRES := 6


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var half := size / 2.0 - Vector3.ONE * 0.015
	root.add_child(Meshes.box(Vector3(size.x, 0.05, size.z), WOOD, Vector3(0, -half.y, 0), "wood"))
	root.add_child(Meshes.box(Vector3(size.x, 0.03, size.z), WOOD, Vector3(0, half.y, 0), "wood"))
	for i in WIRES:
		var share := i / (WIRES - 1.0) * 2.0 - 1.0
		for side: float in [-1.0, 1.0]:
			_wire(root, Vector3(side * half.x, 0, share * half.z), half.y, color, finish)
		_wire(root, Vector3(share * half.x, 0, half.z), half.y, color, finish)
	var door := Node3D.new()
	door.name = "Door"
	door.position = Vector3(-half.x, 0, -half.z)
	for i in WIRES:
		_wire(door, Vector3(i / (WIRES - 1.0) * half.x * 2.0, 0, 0), half.y, color.lightened(0.15), finish)
	for y: float in [-0.5, 0.5]:
		var across := Vector3(half.x * 2.0, 0.02, 0.02)
		door.add_child(Meshes.box(across, color, Vector3(half.x, y * half.y, 0), finish, 0.004))
	root.add_child(door)
	var bird := ChickenModel.new()
	bird.name = "Bird"
	bird.position.y = -half.y + 0.03
	root.add_child(bird)
	return root


static func _wire(root: Node3D, at: Vector3, half: float, color: Color, finish: String) -> void:
	root.add_child(bar(at - Vector3.UP * half, at + Vector3.UP * half, 0.007, color, finish))
