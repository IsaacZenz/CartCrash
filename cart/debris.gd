class_name Debris
extends RigidBody3D
## One or more parts that snapped off a cart together.

const GRACE := 0.35

## Each is {part, at}, where `at` is its place in the world when it broke off.
var pieces: Array[Dictionary] = []

var _age := 0.0
var _center := Vector3.ZERO


func _init() -> void:
	collision_layer = 0
	collision_mask = Layers.GROUND
	mass = 0.001
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.7
	physics_material_override.bounce = 0.25


func is_empty() -> bool:
	return pieces.is_empty()


func add_part(p: CartPart, cart_transform: Transform3D) -> void:
	pieces.append({part = p, at = cart_transform * p.visual.transform})
	_center = _center + (cart_transform * p.at - _center) * p.def.mass / (mass + p.def.mass)
	mass += p.def.mass


func release(velocity: Vector3, spin: float) -> void:
	build(_center)
	linear_velocity = velocity
	angular_velocity = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * spin


func build(center: Vector3) -> void:
	global_position = center
	for piece in pieces:
		var p: CartPart = piece.part
		var local: Transform3D = global_transform.affine_inverse() * piece.at
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = p.def.size * 0.95
		shape.transform = local
		add_child(shape)
		var visual := p.make_look()
		Spinner.stop_all(visual)
		ArmPath.copy(p.visual, visual)
		visual.transform = local
		add_child(visual)
	reset_physics_interpolation()


## Makes it glow, because it came off without a scratch.
func make_perfect() -> void:
	add_child(PerfectGlow.new())


## New debris ignores carts for a moment, so it doesn't jam between them.
func _physics_process(delta: float) -> void:
	_age += delta
	if _age > GRACE:
		collision_layer = Layers.DEBRIS
		collision_mask = Layers.GROUND | Layers.DEBRIS
		set_physics_process(false)
