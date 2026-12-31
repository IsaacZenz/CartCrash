class_name Debris
extends RigidBody3D
## One or more parts that snapped off a cart together.

const GRACE := 0.35

var _age := 0.0
var _center := Vector3.ZERO
var _pieces: Array = []


func _init() -> void:
	collision_layer = 0
	collision_mask = Layers.GROUND
	mass = 0.001
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.7
	physics_material_override.bounce = 0.25


func is_empty() -> bool:
	return _pieces.is_empty()


func add_part(p: CartPart, cart_transform: Transform3D) -> void:
	_pieces.append({part = p, at = cart_transform * p.visual.transform})
	_center = _center + (cart_transform * p.at - _center) * p.def.mass / (mass + p.def.mass)
	mass += p.def.mass


func release(velocity: Vector3, spin: float) -> void:
	global_position = _center
	for piece in _pieces:
		var p: CartPart = piece.part
		var local: Transform3D = global_transform.affine_inverse() * piece.at
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = p.def.size * 0.95
		shape.transform = local
		add_child(shape)
		var visual := p.make_look()
		visual.transform = local
		add_child(visual)
	linear_velocity = velocity
	angular_velocity = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * spin
	reset_physics_interpolation()


## New debris ignores carts for a moment, so it doesn't jam between them.
func _physics_process(delta: float) -> void:
	_age += delta
	if _age > GRACE:
		collision_layer = Layers.DEBRIS
		collision_mask = Layers.GROUND | Layers.DEBRIS
		set_physics_process(false)
