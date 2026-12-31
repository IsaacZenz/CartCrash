class_name PalmShape
## Grows a palm: a bent trunk with a crown of long drooping leaves.

const TRUNK := Color("8a7355")
const LEAF := Color("4f7a35")
const LEAVES := 13
const TALL := 6.4
const PIECES := 6


static func grow(rng: RandomNumberGenerator) -> ArrayMesh:
	var palm := Node3D.new()
	var bend := rng.randf_range(0.5, 1.6)
	var top := Vector3.ZERO
	for i in PIECES:
		var share := float(i + 1) / PIECES
		var next := Vector3(bend * share * share, TALL * share, 0)
		var thick := 0.2 - 0.09 * i / PIECES
		var long := top.distance_to(next) + 0.05
		var piece := Meshes.cylinder(thick, long, TRUNK, (top + next) / 2.0, thick - 0.03, "bark")
		piece.quaternion = Quaternion(Vector3.UP, (next - top).normalized())
		palm.add_child(piece)
		top = next
	var mesh := Bake.mesh(palm)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in LEAVES:
		_add_leaf(tool, top, TAU * i / LEAVES + rng.randf_range(-0.2, 0.2), rng.randf_range(0.1, 0.75))
	var green := StandardMaterial3D.new()
	green.albedo_color = LEAF
	green.vertex_color_use_as_albedo = true
	green.cull_mode = BaseMaterial3D.CULL_DISABLED
	green.roughness = 0.7
	tool.set_material(green)
	return tool.commit(mesh)


## A row of narrow blades along both sides of a drooping rib.
static func _add_leaf(tool: SurfaceTool, from: Vector3, turn: float, lift: float) -> void:
	var out := Vector3.FORWARD.rotated(Vector3.UP, turn)
	var side := out.cross(Vector3.UP)
	var steps := 11
	for i in steps:
		var share := float(i) / steps
		var at := from + out * 3.0 * share + Vector3.UP * (lift * 2.4 * share - 3.0 * share * share)
		var long := 0.85 * sin(PI * (0.12 + 0.85 * share))
		for way: float in [-1.0, 1.0]:
			var tip := at + side * way * long + out * 0.35 + Vector3.DOWN * long * 0.45
			tool.set_color(Color.WHITE.darkened(0.35 * (1.0 - share)))
			tool.set_normal((Vector3.UP + side * way * 0.4).normalized())
			for corner: Vector3 in [at - out * 0.13, at + out * 0.16, tip]:
				tool.add_vertex(corner)
