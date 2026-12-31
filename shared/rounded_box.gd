class_name RoundedBox
## Builds boxes with softened edges, which catch the light like real objects do.

const STEPS := 3
const SIDES: Array[Basis] = [
	Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK),
	Basis(Vector3.LEFT, Vector3.UP, Vector3.FORWARD),
	Basis(Vector3.FORWARD, Vector3.UP, Vector3.RIGHT),
	Basis(Vector3.BACK, Vector3.UP, Vector3.LEFT),
	Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP),
	Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN),
]

static var _made := {}


static func make(size: Vector3, radius: float) -> ArrayMesh:
	var key := [size, radius]
	if not _made.has(key):
		_made[key] = _build(size / 2.0, minf(radius, minf(size.x, minf(size.y, size.z)) * 0.45))
	return _made[key]


static func _build(half: Vector3, radius: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in SIDES.size():
		_add_side(tool, SIDES[i], half, radius, i * (STEPS * 2) ** 2)
	tool.generate_tangents()
	return tool.commit()


static func _add_side(tool: SurfaceTool, side: Basis, half: Vector3, radius: float, first: int) -> void:
	var count := STEPS * 2
	var reach := (side.inverse() * half).abs()
	for row in count:
		for column in count:
			var at := side * Vector3(_step(column, reach.x, radius), _step(row, reach.y, radius), reach.z)
			var core := at.clamp(-half + Vector3.ONE * radius, half - Vector3.ONE * radius)
			var out := (at - core).normalized()
			tool.set_normal(out)
			tool.set_uv(Vector2(column, row) / (count - 1))
			tool.add_vertex(core + out * radius)
	for row in count - 1:
		for column in count - 1:
			var a := first + row * count + column
			for index in [a, a + count, a + 1, a + 1, a + count, a + count + 1]:
				tool.add_index(index)


## Lines close together near both edges, and nothing between them.
static func _step(index: int, reach: float, radius: float) -> float:
	var from_edge := mini(index, STEPS * 2 - 1 - index)
	var at := reach - radius + radius * (1.0 - float(from_edge) / (STEPS - 1))
	return -at if index < STEPS else at
