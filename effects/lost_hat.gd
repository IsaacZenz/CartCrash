class_name LostHat
extends RigidBody3D
## A hat that flies off someone's head and rolls away, or an empty briefcase. It is only for show, so
## every computer lets it roll its own way.

const UP := 5.0
const SPIN := 9.0


func _init(hat: Node3D) -> void:
	collision_layer = 0
	collision_mask = Layers.GROUND
	mass = 0.6
	hat.position = Vector3.ZERO
	add_child(hat)
	var shape := CollisionShape3D.new()
	shape.shape = CylinderShape3D.new()
	shape.shape.radius = 0.15
	shape.shape.height = 0.12
	shape.position.y = 0.06
	add_child(shape)


func fly_from(place: Vector3) -> void:
	global_position = place
	var luck := Luck.new()
	linear_velocity = Vector3(luck.either(2), UP, luck.either(2))
	angular_velocity = luck.any_way(SPIN)
	reset_physics_interpolation()
