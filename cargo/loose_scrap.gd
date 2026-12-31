class_name LooseScrap
extends RigidBody3D
## One small piece of scrap from a burst container: wood, metal, electrical, bone or cash.

const GRACE := 0.25
const SPREAD := 3.2
const LIFT := 4.0

## The number that decided what this piece is.
var look_number: int
## What to call it, such as "pipe".
var title: String
var worth: Dictionary

var _age := 0.0


func _init(number: int) -> void:
	look_number = number
	var look := ScrapLooks.pick(number)
	title = look.title
	worth = ScrapValue.of_piece(look.material)
	add_child(look.model)
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = look.size
	add_child(shape)
	mass = 1.2
	collision_layer = 0
	collision_mask = Layers.GROUND
	angular_damp = 0.6
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.7
	physics_material_override.bounce = 0.35


func fling(from: Vector3, carried: Vector3, violence: float) -> void:
	global_position = from + Vector3(randf_range(-0.15, 0.15), randf_range(0, 0.2), randf_range(-0.15, 0.15))
	rotation = Vector3(randf(), randf(), randf()) * TAU
	var power := clampf(violence / 8.0, 0.5, 1.6)
	var out := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * SPREAD
	linear_velocity = carried * 0.7 + (out + Vector3.UP * randf_range(0.4, 1.4) * LIFT) * power
	angular_velocity = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 14.0
	reset_physics_interpolation()


## Passes through carts for good, so it never jams a wheel.
func _physics_process(delta: float) -> void:
	_age += delta
	if _age > GRACE:
		collision_layer = Layers.LOOSE_SCRAP
		collision_mask = Layers.GROUND | Layers.LOOSE_SCRAP
		set_physics_process(false)
