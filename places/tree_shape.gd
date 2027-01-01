class_name TreeShape
## Grows a tree: a bark trunk, and flat pictures of branches fanned out around it.

const BARK := Color("9a8068")
const PINE := Color("b9c79a")


static func pine(rng: RandomNumberGenerator, tint := PINE) -> ArrayMesh:
	var mesh := _trunk(0.17, 7.2)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var levels := 15
	for level in levels:
		var up := float(level) / (levels - 1)
		var length := lerpf(2.5, 0.7, up) * rng.randf_range(0.85, 1.1)
		var count := 7 if up < 0.7 else 5
		for i in count:
			var turn := TAU * (i + rng.randf_range(-0.2, 0.2)) / count + level * 0.7
			var droop := lerpf(1.75, 0.75, up) + rng.randf_range(-0.12, 0.12)
			_add_branch(tool, Vector3.UP * lerpf(1.3, 6.8, up), turn, droop, length)
	return _finish(tool, mesh, "pine_leaves", tint)


static func oak(rng: RandomNumberGenerator) -> ArrayMesh:
	var mesh := _trunk(0.24, 3.8)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 130:
		# Branches start inside a round crown and point outward.
		var turn := rng.randf() * TAU
		var tilt := acos(rng.randf_range(-0.45, 1.0))
		var out := Vector3(sin(tilt) * sin(turn), cos(tilt) * 0.85, sin(tilt) * cos(turn))
		var from := Vector3.UP * 4.1 + out * rng.randf_range(0.5, 1.5)
		_add_branch(tool, from, turn, tilt + rng.randf_range(-0.4, 0.4), rng.randf_range(1.3, 1.9))
	return _finish(tool, mesh, "oak_leaves", Color("c3c69a"))


static func _trunk(radius: float, height: float) -> ArrayMesh:
	var trunk := CylinderMesh.new()
	trunk.bottom_radius = radius
	trunk.top_radius = radius * 0.15
	trunk.height = height
	trunk.radial_segments = 9
	trunk.rings = 1
	var tool := SurfaceTool.new()
	tool.append_from(trunk, 0, Transform3D(Basis.IDENTITY, Vector3.UP * height / 2.0))
	tool.set_material(Finishes.make("bark", BARK))
	return tool.commit()


## One picture of a branch. `tilt` is 0 straight up, and PI / 2 level.
static func _add_branch(tool: SurfaceTool, from: Vector3, turn: float, tilt: float, length: float) -> void:
	var facing := Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, tilt)
	var along := facing * Vector3.UP * length
	var side := facing * Vector3.RIGHT * length * 0.5
	var normal := (from + along - Vector3.UP * 2.5).normalized().lerp(Vector3.UP, 0.4).normalized()
	# Leaves are lit as if the crown were solid, which hides that they are flat.
	Scatter.add_card(tool, [from - side, from + side, from + side + along, from - side + along], normal)


static func _finish(tool: SurfaceTool, mesh: ArrayMesh, leaves: String, tint: Color) -> ArrayMesh:
	tool.set_material(Scatter.cut_out(leaves, tint))
	return tool.commit(mesh)
