extends Node3D
## Rows of brick and concrete buildings on both sides of the street.

const COLORS: Array[Color] = [Color("8c4b3a"), Color("a5785a"), Color("8f8b84"), Color("6f5a50"), Color("b9a88a"),
	Color("5b6672")]
const DEEP := 14.0
## Where the front of the houses is, from the middle of the road.
const FRONT := 16.0

var _ground: Ground


func _init(ground: Ground) -> void:
	_ground = ground
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for side: float in [-1.0, 1.0]:
		var z := -ground.end()
		while z < ground.end():
			var wide := rng.randf_range(9.0, 17.0)
			# Now and then an alley.
			var gap := 3.0 if rng.randf() < 0.2 else 0.0
			_add_house(rng, side, z + wide / 2.0, wide)
			z += wide + gap


func _add_house(rng: RandomNumberGenerator, side: float, z: float, wide: float) -> void:
	var ground := minf(_ground.height(side * FRONT, z - wide / 2.0), _ground.height(side * FRONT, z + wide / 2.0))
	var tall := 3.4 * rng.randi_range(3, 9) + 1.0
	# Its foot goes down into the slope.
	var buried := 6.0
	var house := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(DEEP, tall + buried, wide)
	house.mesh = box
	house.position = Vector3(side * (FRONT + DEEP / 2.0), ground + (tall - buried) / 2.0, z)
	var paint := ShaderMaterial.new()
	paint.shader = load("res://places/shaders/house.gdshader")
	paint.set_shader_parameter("brick", COLORS[rng.randi() % COLORS.size()])
	paint.set_shader_parameter("wall", load("res://textures/paint.jpg"))
	paint.set_shader_parameter("street", ground - house.position.y)
	paint.set_shader_parameter("roof", tall - (tall - buried) / 2.0)
	house.material_override = paint
	add_child(house)
	var ledge := Meshes.box(Vector3(DEEP + 0.7, 0.5, wide + 0.05), COLORS[2], Vector3.ZERO, "paint")
	ledge.position = Vector3(house.position.x, ground + tall, z)
	add_child(ledge)
	if rng.randf() < 0.5:
		_add_awning(rng, side, ground + 3.1, z, wide)


func _add_awning(rng: RandomNumberGenerator, side: float, y: float, z: float, wide: float) -> void:
	var color := Color.from_hsv(rng.randf(), 0.6, 0.55)
	var awning := Meshes.box(Vector3(1.6, 0.08, wide * 0.7), color, Vector3(side * (FRONT - 0.7), y, z), "plain")
	awning.rotation.z = -side * -0.35
	add_child(awning)
