extends PartLook
## The bucket of a digger on two arms, open in front. Points along -Z. "Arms" is what swings up: see
## ScoopSwing.

const THICK := 0.04
const STEEL := Color("5d6063")
const TEETH := 6
## The curved back of the bucket, from the front edge to the top: how far back and how high, as
## shares of the bucket.
const CURVE: Array[Vector2] = [
	Vector2(0.0, 0.0), Vector2(0.55, 0.0), Vector2(0.85, 0.14), Vector2(1.0, 0.42), Vector2(0.97, 0.75), Vector2(0.8, 1.0),
]


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var arms := Node3D.new()
	arms.name = "Arms"
	arms.position = Vector3(0, 0, size.z / 2.0 - 0.06)
	root.add_child(arms)
	var plate := Vector3(size.x * 0.6, size.y * 0.5, 0.06)
	root.add_child(Meshes.box(plate, STEEL, Vector3(0, 0, size.z / 2.0 - 0.03), "metal"))
	# From here on, everything is measured from the hinge.
	var depth := size.z * 0.72
	var front := -size.z + 0.06
	for i in CURVE.size() - 1:
		var from := Vector3(0, (CURVE[i].y - 0.5) * size.y, front + CURVE[i].x * depth)
		var to := Vector3(0, (CURVE[i + 1].y - 0.5) * size.y, front + CURVE[i + 1].x * depth)
		var piece := Meshes.box(Vector3(size.x, THICK, from.distance_to(to) + THICK * 0.6), color, (from + to) / 2.0, finish)
		piece.rotation.x = -atan2(to.y - from.y, to.z - from.z)
		arms.add_child(piece)
	for side: float in [-1.0, 1.0]:
		var cheek := _make_cheek(size, depth, color.darkened(0.15), finish)
		cheek.position = Vector3(side * (size.x - THICK) / 2.0, 0, front)
		arms.add_child(cheek)
		var arm := Vector3(0.07, 0.1, size.z * 0.24)
		arms.add_child(Meshes.box(arm, STEEL, Vector3(side * size.x * 0.24, 0, -arm.z / 2.0 + 0.04), "metal"))
	for i in TEETH:
		var x := (i - (TEETH - 1) / 2.0) * size.x / TEETH
		arms.add_child(Meshes.box(Vector3(0.07, THICK * 1.3, 0.14), STEEL, Vector3(x, -size.y / 2.0, front - 0.03), "metal"))
	return root


## One side of the bucket, cut out along its curve.
static func _make_cheek(size: Vector3, depth: float, color: Color, finish: String) -> MeshInstance3D:
	var flat := PackedVector2Array()
	for point in CURVE:
		flat.append(Vector2(-point.x * depth, (point.y - 0.5) * size.y))
	var cheek := MeshInstance3D.new()
	cheek.mesh = CutOut.make(flat, THICK)
	cheek.material_override = Finishes.make(finish, color)
	# The shape is drawn facing along X, and has to face along Z.
	cheek.rotation.y = PI / 2.0
	return cheek
