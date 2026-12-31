extends PartLook
## One plain board with nails at both ends.

const NAIL := Color("55504a")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	# Turned sideways so the wood grain runs along the board.
	var board := Meshes.box(Vector3(size.z, size.y, size.x), color, Vector3.ZERO, finish)
	board.rotation.y = PI / 2.0
	root.add_child(board)
	var is_upright := size.y > size.x
	for end in [-1.0, 1.0]:
		for side in [-1.0, 1.0]:
			var at := Vector3(size.x * 0.5, side * size.y * 0.25, end * (size.z / 2.0 - 0.07))
			if not is_upright:
				at = Vector3(side * size.x * 0.25, size.y * 0.5, end * (size.z / 2.0 - 0.07))
			root.add_child(Meshes.ball(0.013, NAIL, at, "metal"))
	return root
