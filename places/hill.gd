class_name Hill
extends StaticBody3D
## Two slopes facing each other across a valley floor. Z runs along the track.

const TOP := 31.0
const FLOOR_END := 9.0
const SLOPE_END := 94.0
const END := 116.0
const HALF_WIDTH := 21.0
const TRACK := 8.0
const STEP := 1.5


static func height(x: float, z: float) -> float:
	var s := clampf((absf(z) - FLOOR_END) / (SLOPE_END - FLOOR_END), 0.0, 1.0)
	var along := TOP * s * s * (3.0 - 2.0 * s)
	var bank := maxf(absf(x) - TRACK, 0.0)
	var bumps := 0.07 * sin(z * 0.55 + x * 0.3) + 0.05 * sin(x * 0.9 - z * 0.2)
	return along + bank * bank * 0.075 + bumps


## The angle to tilt something by so it sits flat on the slope.
static func slope(x: float, z: float) -> float:
	return -atan2(height(x, z + 1.0) - height(x, z - 1.0), 2.0)


func _init() -> void:
	collision_layer = Layers.GROUND
	collision_mask = 0
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.6
	var mesh := _make_mesh()
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	add_child(visual)
	var shape := CollisionShape3D.new()
	shape.shape = mesh.create_trimesh_shape()
	add_child(shape)
	add_child(HillTrees.new())


func _make_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	for i in int(HALF_WIDTH * 2.0 / STEP):
		_add_strip(tool, -HALF_WIDTH + i * STEP)
	tool.generate_normals()
	var mesh := tool.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 1.0
	mesh.surface_set_material(0, material)
	return mesh


## One strip of ground running the length of the track.
func _add_strip(tool: SurfaceTool, x: float) -> void:
	var on_track := absf(x + STEP / 2.0) < TRACK - 1.0
	var z := -END
	while z < END:
		var a := _point(x, z)
		var b := _point(x + STEP, z)
		var c := _point(x + STEP, z + STEP)
		var d := _point(x, z + STEP)
		_triangle(tool, a, b, c, on_track)
		_triangle(tool, a, c, d, on_track)
		z += STEP


func _point(x: float, z: float) -> Vector3:
	return Vector3(x, height(x, z), z)


func _triangle(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, on_track: bool) -> void:
	var mid := (a + b + c) / 3.0
	var shade := 0.05 * sin(mid.x * 12.9 + mid.z * 78.2)
	var color := Color("c9a06a") if on_track else Color("7cb75a")
	color = color.lightened(shade) if shade > 0.0 else color.darkened(-shade)
	for p in [a, b, c]:
		tool.set_color(color)
		tool.add_vertex(p)
