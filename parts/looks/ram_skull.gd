extends PartLook
## The skull of a ram with two curled horns.

const HOLE := Color("1d1916")
const HORN := Color("8a6d4a")
const PIECES := 10


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(blob(Vector3(0.34, 0.34, 0.36), color, Vector3(0, 0.08, 0.02), finish))
	root.add_child(Meshes.box(Vector3(0.18, 0.2, 0.26), color, Vector3(0, -0.1, -0.11), finish, 0.06))
	root.add_child(Meshes.box(Vector3(0.3, 0.3, 0.06), color.darkened(0.5), Vector3(0, 0, size.z / 2.0 - 0.03), "wood"))
	for side: float in [-1.0, 1.0]:
		root.add_child(Meshes.ball(0.05, HOLE, Vector3(side * 0.12, 0.05, -0.1)))
		root.add_child(Meshes.ball(0.022, HOLE, Vector3(side * 0.045, -0.12, -0.235)))
		_horn(root, side, size, finish)
	return root


## Grows out of the top of the head and curls around once.
static func _horn(root: Node3D, side: float, size: Vector3, finish: String) -> void:
	var before := Vector3(side * 0.1, 0.18, 0.05)
	for i in PIECES:
		var share := (i + 1.0) / PIECES
		var turn := share * 5.0
		var curl := lerpf(0.23, 0.08, share)
		var middle := Vector3(side * lerpf(0.2, size.x * 0.46, share), 0.04, 0.02)
		var next := middle + Vector3(0, cos(turn) * curl, sin(turn) * curl)
		var thick := lerpf(0.085, 0.015, float(i) / PIECES)
		var shade := HORN.darkened(0.12 * (i % 2))
		root.add_child(bar(before, next, thick, shade, finish, lerpf(0.085, 0.015, share)))
		root.add_child(Meshes.ball(lerpf(0.085, 0.015, share), shade, next, finish))
		before = next
