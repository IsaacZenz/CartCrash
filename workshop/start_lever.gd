class_name StartLever
extends Node3D
## The big lever beside the cart, with three lamps above it that count down. This is what it looks
## like and how it moves. What pulling it does is decided in LeverCorner. You stand on its +Z side.

const RED := Color("c8322b")
const CREAM := Color("efe6d2")
const WOOD := Color("7a5533")
const STEEL := Color("5d6468")
const GO := Color("58d05f")
## How close you have to be, in metres.
const REACH := 1.9
const PIVOT := 0.62
const ARM := 0.95
## How far the arm leans away from you before, and towards you after, in radians.
const LEAN := 0.6
## How fast it swings over, in radians per second.
const SWING := 6.0
const POST := 2.3
const LAMPS := 3
const LIT := 1.3

var is_pulled := false

var _arm := Node3D.new()
var _lamps: Array[MeshInstance3D] = []


func _init() -> void:
	# The arm moves every frame, not every physics step.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_add_stand()
	_add_arm()
	_add_sign()


func is_close(to: Vector3) -> bool:
	return global_position.distance_to(to) < REACH


## Lights this many lamps, from left to right. The last one is green.
func light(count: int) -> void:
	for i in LAMPS:
		_lamps[i].material_override.emission_energy_multiplier = LIT if i < count else 0.0


func _process(delta: float) -> void:
	_arm.rotation.x = move_toward(_arm.rotation.x, LEAN if is_pulled else -LEAN, delta * SWING)


func _add_stand() -> void:
	add_child(Meshes.box(Vector3(0.9, 0.1, 0.9), WOOD, Vector3(0, 0.05, 0), "wood"))
	for side: float in [-1.0, 1.0]:
		add_child(Meshes.box(Vector3(0.07, PIVOT, 0.4), STEEL, Vector3(side * 0.13, 0.1 + PIVOT / 2.0, 0), "metal"))
	var axle := Meshes.cylinder(0.05, 0.4, STEEL.darkened(0.3), Vector3(0, PIVOT, 0), -1.0, "metal")
	axle.rotation.z = PI / 2.0
	add_child(axle)
	var solid := StaticBody3D.new()
	solid.collision_layer = Layers.WALKERS
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(0.9, 2.0, 0.9)
	shape.position.y = 1.0
	solid.add_child(shape)
	add_child(solid)


func _add_arm() -> void:
	_arm.position.y = PIVOT
	_arm.rotation.x = -LEAN
	_arm.add_child(Meshes.cylinder(0.035, ARM, STEEL, Vector3(0, ARM / 2.0, 0), -1.0, "metal"))
	_arm.add_child(Meshes.ball(0.12, RED, Vector3(0, ARM, 0), "ceramic"))
	add_child(_arm)


## Stands behind the lever, so that you see it from the shops too.
func _add_sign() -> void:
	for side: float in [-1.0, 1.0]:
		for i in 6:
			var size := POST / 6.0
			var at := Vector3(side * 0.62, size * (i + 0.5), -0.4)
			add_child(Meshes.cylinder(0.045, size, RED if i % 2 else CREAM, at, -1.0, "paint"))
	add_child(Meshes.box(Vector3(1.5, 0.62, 0.07), RED, Vector3(0, POST, -0.4), "paint", 0.03))
	for facing: float in [0.0, PI]:
		var words := Label3D.new()
		words.text = "START"
		words.font = SignLook.title_font()
		words.font_size = 96
		words.pixel_size = 0.003
		words.outline_size = 20
		words.position = Vector3(0, POST + 0.1, -0.4 + (0.042 if facing == 0.0 else -0.042))
		words.rotation.y = facing
		add_child(words)
	for i in LAMPS:
		var color := GO if i == LAMPS - 1 else Color("ffb02e")
		var at := Vector3((i - 1) * 0.3, POST - 0.17, -0.35)
		var lamp := VanityLook.glowing(Meshes.ball(0.07, color, at))
		# Dark glass, so that you see whether it is on.
		lamp.material_override.albedo_color = color.darkened(0.7)
		_lamps.append(lamp)
		add_child(lamp)
	light(0)
