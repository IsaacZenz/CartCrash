class_name Hill
extends StaticBody3D
## Two slopes facing each other across a valley floor. Z runs along the track.
## This file is the shape of the ground. What it looks like is in ground.gdshader.

const TOP := 31.0
const FLOOR_END := 9.0
const SLOPE_END := 94.0
const END := 170.0
const HALF_WIDTH := 81.0
const TRACK := 8.0
const STEP := 1.5
## Past this distance from the track the banks level off into rolling hills.
const BANK := 13.0
const BANK_STEEPNESS := 0.075
const HILLS := 10.0


static func height(x: float, z: float) -> float:
	var s := clampf((absf(z) - FLOOR_END) / (SLOPE_END - FLOOR_END), 0.0, 1.0)
	var along := TOP * s * s * (3.0 - 2.0 * s)
	var out := maxf(absf(x) - TRACK, 0.0)
	var bank := minf(out, BANK)
	var beyond := out - bank
	var rolling := 2.0 * BANK * BANK_STEEPNESS * HILLS * (1.0 - exp(-beyond / HILLS))
	rolling += 0.12 * beyond * sin(z * 0.045 + signf(x)) * minf(beyond / 20.0, 1.0)
	var bumps := 0.07 * sin(z * 0.55 + x * 0.3) + 0.05 * sin(x * 0.9 - z * 0.2)
	return along + bank * bank * BANK_STEEPNESS + rolling + bumps


## The angle to tilt something by so it sits flat on the slope.
static func slope(x: float, z: float) -> float:
	return -atan2(height(x, z + 1.0) - height(x, z - 1.0), 2.0)


static func on_ground(x: float, z: float) -> Vector3:
	return Vector3(x, height(x, z), z)


## Which way the ground faces.
static func facing(x: float, z: float) -> Vector3:
	var across := Vector3(2.0, height(x + 1.0, z) - height(x - 1.0, z), 0.0)
	var along := Vector3(0.0, height(x, z + 1.0) - height(x, z - 1.0), 2.0)
	return along.cross(across).normalized()


func _init() -> void:
	collision_layer = Layers.GROUND
	collision_mask = 0
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.6
	var mesh := _make_mesh()
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = _make_paint()
	add_child(visual)
	var shape := CollisionShape3D.new()
	shape.shape = mesh.create_trimesh_shape()
	add_child(shape)
	for scenery: Node3D in [Trees.new(), Grass.new(), Rocks.new()]:
		add_child(scenery)


func _make_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var across := int(HALF_WIDTH * 2.0 / STEP) + 1
	var along := int(END * 2.0 / STEP) + 1
	for i in across:
		for j in along:
			tool.add_vertex(on_ground(-HALF_WIDTH + i * STEP, -END + j * STEP))
	for i in across - 1:
		for j in along - 1:
			var a := i * along + j
			for index in [a, a + along, a + along + 1, a, a + along + 1, a + 1]:
				tool.add_index(index)
	tool.generate_normals()
	return tool.commit()


func _make_paint() -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = load("res://places/ground.gdshader")
	for picture in ["grass", "dirt", "dirt_normal"]:
		paint.set_shader_parameter(picture, load("res://textures/%s.jpg" % picture))
	paint.set_shader_parameter("track", TRACK)
	return paint
