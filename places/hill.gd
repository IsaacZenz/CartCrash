class_name Hill
extends StaticBody3D
## The ground of a run, to stand on and to look at. Ground has its shape. What it looks like is in the place's
## ground shader.

const HALF_WIDTH := 81.0
const STEP := 1.5

var _ground: Ground


func _init(context: RunContext) -> void:
	_ground = context.ground
	var place := _ground.level.place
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
	if place.walls:
		_add_walls()
	add_child(PatchLooks.new(_ground, context.patches))
	for scene: String in place.scenery:
		add_child(load("res://places/scenery/%s.gd" % scene).new(_ground))


func _make_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var across := int(HALF_WIDTH * 2.0 / STEP) + 1
	var along := (int(_ground.end() / STEP) * 2 if _ground.is_mirrored else int(_ground.end() * 2.0 / STEP)) + 1
	# The same little triangles on both sides too, when it has to be fair.
	var from := -floorf(_ground.end() / STEP) * STEP if _ground.is_mirrored else -_ground.end()
	for i in across:
		for j in along:
			var at := _ground.on_ground(-HALF_WIDTH + i * STEP, from + j * STEP)
			# The shader reads how far this is from the middle of the road.
			tool.set_uv(Vector2(at.x - _ground.road_x(at.z), at.z))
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
		shape.shape.size = Vector3(2.0, _ground.level.place.top + 40.0, _ground.end() * 2.0)
		shape.position = Vector3(side * (_ground.level.place.walls + 1.0), _ground.level.place.top / 2.0, 0)
		walls.add_child(shape)
	add_child(walls)


func _make_paint() -> ShaderMaterial:
	var look := _ground.level.place.ground_look
	var paint := ShaderMaterial.new()
	paint.shader = _ground.level.place.ground
	for picture in ["grass", "dirt", "dirt_normal"]:
		paint.set_shader_parameter(picture, load("res://textures/%s.jpg" % picture))
	paint.set_shader_parameter("track", Ground.TRACK)
	for setting: String in look:
		paint.set_shader_parameter(setting, look[setting])
	return paint
