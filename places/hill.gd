class_name Hill
extends StaticBody3D
## Two slopes facing each other across a valley floor. Z runs along the track.
## This file is the shape of the ground, for whichever level is in use. What it looks like is in the
## place's ground shader.

const FLOOR_END := 9.0
## Ground behind the top of the slope.
const BEHIND := 76.0
const HALF_WIDTH := 81.0
const TRACK := 8.0
const STEP := 1.5
## Past this distance from the track the banks level off into rolling hills.
const BANK := 13.0
const HILLS := 10.0
## Bends and humps start this far from the middle, so carts meet on a straight piece of road.
const STRAIGHT := 42.0
const EASE_IN := 24.0
## How quickly bends and humps follow each other, in radians per metre.
const BENDS := 0.05
const HUMPS := 0.23

## The level everything stands on now.
static var level := Level.new(0)
## In a versus match both sides get exactly the same slope, down to every bump. Otherwise the little bumps
## are different on each side.
static var is_mirrored := false


## From here on the ground is that level's. What was built before has to be built again.
static func use(next: Level, mirrored := false) -> void:
	level = next
	is_mirrored = mirrored


## Where a cart starts.
static func start_z() -> float:
	return level.length - 10.0


## How far the ground goes.
static func end() -> float:
	return level.length + BEHIND


## The middle of the road.
static func road_x(z: float) -> float:
	return signf(z) * level.place.winding * sin((absf(z) - STRAIGHT) * BENDS) * _off_the_flat(z)


static func height(x: float, z: float) -> float:
	var place := level.place
	var small := 1.0
	if is_mirrored:
		# Flat in the very middle, where the two sides meet.
		small = smoothstep(0.0, FLOOR_END, absf(z))
		if z < 0.0:
			x = -x
			z = -z
	var s := clampf((absf(z) - FLOOR_END) / (level.length - FLOOR_END), 0.0, 1.0)
	var along := place.top * s * s * (3.0 - 2.0 * s)
	if place.humps:
		along += place.humps * sin((absf(z) - STRAIGHT) * HUMPS) * _off_the_flat(z)
	if place.winding:
		x -= road_x(z)
	var out := maxf(absf(x) - TRACK, 0.0)
	var bank := minf(out, BANK)
	var beyond := out - bank
	var rolling := 2.0 * BANK * place.bank * HILLS * (1.0 - exp(-beyond / HILLS))
	rolling += place.rolling * 0.12 * beyond * sin(z * 0.045 + signf(x)) * minf(beyond / 20.0, 1.0) * small
	var bumps := 0.07 * sin(z * 0.55 + x * 0.3) + 0.05 * sin(x * 0.9 - z * 0.2)
	return along + bank * bank * place.bank + rolling + bumps * small * minf(place.rolling, 1.0)


## 0 in the middle of the valley and at the top, where carts are built, and 1 on the way down.
static func _off_the_flat(z: float) -> float:
	var from_top := level.length - 14.0 - absf(z)
	return smoothstep(0.0, EASE_IN, absf(z) - STRAIGHT) * smoothstep(0.0, EASE_IN, from_top)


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


func _init(context: RunContext) -> void:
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
	if level.place.walls:
		_add_walls()
	add_child(PatchLooks.new(context.patches))
	for scene: String in level.place.scenery:
		add_child(load("res://places/scenery/%s.gd" % scene).new())


func _make_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var across := int(HALF_WIDTH * 2.0 / STEP) + 1
	var along := (int(end() / STEP) * 2 if is_mirrored else int(end() * 2.0 / STEP)) + 1
	# The same little triangles on both sides too, when it has to be fair.
	var from := -floorf(end() / STEP) * STEP if is_mirrored else -end()
	for i in across:
		for j in along:
			var at := on_ground(-HALF_WIDTH + i * STEP, from + j * STEP)
			# The shader reads how far this is from the middle of the road.
			tool.set_uv(Vector2(at.x - road_x(at.z), at.z))
			tool.add_vertex(at)
	for i in across - 1:
		for j in along - 1:
			var a := i * along + j
			for index in [a, a + along, a + along + 1, a, a + along + 1, a + 1]:
				tool.add_index(index)
	tool.generate_normals()
	return tool.commit()


## They keep carts and loose scrap in. People turn around before they get there.
func _add_walls() -> void:
	var walls := StaticBody3D.new()
	walls.collision_layer = Layers.DEBRIS | Layers.LOOSE_SCRAP
	walls.collision_mask = 0
	for side in [-1.0, 1.0]:
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = Vector3(2.0, level.place.top + 40.0, end() * 2.0)
		shape.position = Vector3(side * (level.place.walls + 1.0), level.place.top / 2.0, 0)
		walls.add_child(shape)
	add_child(walls)


func _make_paint() -> ShaderMaterial:
	var look := level.place.ground_look
	var paint := ShaderMaterial.new()
	paint.shader = level.place.ground
	for picture in ["grass", "dirt", "dirt_normal"]:
		paint.set_shader_parameter(picture, load("res://textures/%s.jpg" % picture))
	paint.set_shader_parameter("track", TRACK)
	for setting: String in look:
		paint.set_shader_parameter(setting, look[setting])
	return paint
