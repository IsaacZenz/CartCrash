extends PartLook
## A deck of uneven boards nailed across two beams.

const COUNT := 6
const NAIL := Color("55504a")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var width := size.x / COUNT
	for i in COUNT:
		var x := (i - (COUNT - 1) / 2.0) * width
		var shade := color.darkened(0.1 * (i % 3)).lightened(0.04 * (i % 2))
		var length := size.z + 0.05 * (i % 2)
		# Turned sideways so the wood grain runs along the board.
		var board := Meshes.box(Vector3(length, size.y * 0.45, width - 0.012), shade, Vector3(x, size.y * 0.27, 0), finish)
		board.rotation.y = PI / 2.0
		root.add_child(board)
		for z in [-0.35, 0.35]:
			root.add_child(Meshes.ball(0.012, NAIL, Vector3(x, size.y * 0.5, z), "metal"))
	for z in [-0.35, 0.35]:
		var beam := Vector3(size.x, size.y * 0.5, 0.12)
		root.add_child(Meshes.box(beam, color.darkened(0.35), Vector3(0, -size.y * 0.25, z), finish))
	return root
