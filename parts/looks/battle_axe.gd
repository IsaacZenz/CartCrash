extends PartLook
## A huge axe with two blades, lying flat, so it cuts whichever way it is swung. Points along -Z.

const WOOD := Color("6f4a2c")
const LEATHER := Color("3c2a20")
const THICK := 0.05
## How much thicker the sharpened rim is, so it shows on both faces.
const RIM := 0.008
## How far the middle of the head is from the front end.
const HEAD := 0.62
## One blade, as [away from the handle, towards the front]. The first and last point are at the handle.
const BLADE: Array[Vector2] = [
	Vector2(0.03, 0.15), Vector2(0.2, 0.2), Vector2(0.36, 0.36), Vector2(0.42, 0.52), Vector2(0.47, 0.3),
	Vector2(0.495, 0.0), Vector2(0.47, -0.3), Vector2(0.42, -0.52), Vector2(0.36, -0.36), Vector2(0.2, -0.2),
	Vector2(0.03, -0.15),
]
## The points of BLADE that are its edge.
const EDGE_FROM := 3
const EDGE_TO := 7


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var tip := -size.z / 2.0
	var end := size.z / 2.0
	var head := tip + HEAD
	root.add_child(bar(Vector3(0, 0, end), Vector3(0, 0, head - 0.2), 0.05, WOOD, "wood"))
	for side: float in [-1.0, 1.0]:
		root.add_child(_plate(BLADE, side, head, THICK, color, finish))
		root.add_child(_plate(_edge(), side, head, THICK + RIM, color.lightened(0.55), finish))
		for along: float in [-0.08, 0.08]:
			root.add_child(Meshes.ball(0.022, color.darkened(0.4), Vector3(side * 0.13, THICK / 2.0, head + along), finish))
	root.add_child(Meshes.box(Vector3(0.15, 0.14, 0.36), color.darkened(0.45), Vector3(0, 0, head), finish))
	root.add_child(bar(Vector3(0, 0, head - 0.18), Vector3(0, 0, tip), 0.055, color.darkened(0.2), finish, 0.004))
	for i in 9:
		root.add_child(lay_down(Meshes.ring(0.064, 0.022, LEATHER, Vector3(0, 0, end - 0.2 - i * 0.05), "fabric")))
	root.add_child(lay_down(Meshes.cylinder(0.08, 0.1, color.darkened(0.45), Vector3(0, 0, end - 0.05), -1.0, finish)))
	return root


## The sharpened rim: the edge of the blade, and the same line a little further out.
static func _edge() -> Array[Vector2]:
	var rim: Array[Vector2] = []
	for i in range(EDGE_FROM, EDGE_TO + 1):
		rim.append(BLADE[i] + Vector2(0.03, 0) * (1.0 - absf(BLADE[i].y) / 0.52))
	for i in range(EDGE_TO, EDGE_FROM - 1, -1):
		rim.append(BLADE[i] * Vector2(0.86, 0.9))
	return rim


static func _plate(
	flat: Array[Vector2], side: float, head: float, thick: float, color: Color, finish: String
) -> Node3D:
	var points := PackedVector2Array()
	for point in flat:
		points.append(Vector2(point.x * side, point.y))
	var plate := MeshInstance3D.new()
	plate.mesh = CutOut.make(points, thick)
	plate.material_override = Finishes.make(finish, color)
	plate.position.z = head
	# The shape is drawn standing up, and has to lie down with its top to the front.
	plate.rotation.x = -PI / 2.0
	return plate
