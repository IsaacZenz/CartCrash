extends PartLook
## A wooden crate with a frame around thinner boards.

const FRAME := 0.07


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var inner := size - Vector3.ONE * 0.05
	for i in 4:
		var board := Vector3(inner.x, inner.y / 4.0 - 0.01, inner.z)
		var y := (i - 1.5) * inner.y / 4.0
		root.add_child(Meshes.box(board, color.darkened(0.08 * (i % 3)), Vector3(0, y, 0), finish))
	var frame := color.lightened(0.08)
	for a in [-0.5, 0.5]:
		for b in [-0.5, 0.5]:
			var out := size - Vector3.ONE * FRAME
			root.add_child(Meshes.box(Vector3(FRAME, size.y, FRAME), frame, Vector3(a * out.x, 0, b * out.z), finish))
			root.add_child(Meshes.box(Vector3(size.x, FRAME, FRAME), frame, Vector3(0, a * out.y, b * out.z), finish))
			root.add_child(Meshes.box(Vector3(FRAME, FRAME, size.z), frame, Vector3(a * out.x, b * out.y, 0), finish))
	return root
