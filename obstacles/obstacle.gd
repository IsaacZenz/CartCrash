class_name Obstacle
extends RigidBody3D
## Something on the road. This kind stands still until it is hit. Others are in Crosser, Roller
## and LogSwing. The host moves them, and on a friend's computer they only go where the host says.

## A cart ran into it.
signal struck(at: Vector3, cart: Cart)

## Physics only starts when a cart is this close, in metres. Until then it can't slide away.
const WAKE := 4.5
## Seconds before the same thing counts as hit again.
const AGAIN := 1.0
const RISE_SPEED := 4.0

var def: ObstacleDef
## Seconds since it was last hit.
var _since_hit := INF
var _is_rising := false


func _init(kind: ObstacleDef) -> void:
	def = kind
	mass = def.mass
	collision_layer = Layers.DEBRIS
	collision_mask = Layers.GROUND | Layers.CARTS | Layers.DEBRIS | Layers.PEOPLE
	freeze = true
	contact_monitor = true
	max_contacts_reported = 4
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.9
	var shape := CollisionShape3D.new()
	shape.shape = _make_shape()
	add_child(shape)
	var look: Node3D = load("res://obstacles/looks/%s.gd" % def.look).new()
	look.position.y = 0.0 if def.is_round else -def.size.y / 2.0
	add_child(look)
	body_entered.connect(_on_touched)


## Puts it on the ground, facing along `yaw`.
func stand(x: float, z: float, yaw: float) -> void:
	position = Hill.on_ground(x, z) + Vector3.UP * (def.size.y / 2.0 + 0.02)
	basis = Basis(Vector3.UP, yaw)


## One step, on the host. `gap` is how far the nearest cart is.
func step(delta: float, gap: float) -> void:
	_since_hit += delta
	if freeze and gap < WAKE:
		freeze = false
	if def.gets_up and _since_hit < INF and _since_hit > def.gets_up:
		_rise(delta)


## Turns upright again, standing on the ground.
func _rise(delta: float) -> void:
	if not _is_rising:
		_is_rising = true
		freeze = true
		freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	var ground := Hill.on_ground(global_position.x, global_position.z)
	var ahead := (-global_basis.z).slide(Vector3.UP)
	var upright := Basis.looking_at(ahead.normalized() if ahead.length() > 0.1 else Vector3.FORWARD)
	var share := 1.0 - exp(-delta * RISE_SPEED)
	global_basis = Basis(global_basis.get_rotation_quaternion().slerp(upright.get_rotation_quaternion(), share))
	global_position = global_position.lerp(ground + Vector3.UP * def.size.y / 2.0, share)
	if global_basis.y.y > 0.995:
		# It stays put until the next cart, or it would slide down the slope.
		_is_rising = false
		_since_hit = INF


func _make_shape() -> Shape3D:
	if def.is_round:
		var ball := SphereShape3D.new()
		ball.radius = def.size.y / 2.0
		return ball
	var box := BoxShape3D.new()
	box.size = def.size
	return box


func _on_touched(body: Node) -> void:
	if body is Cart and (_since_hit > AGAIN):
		_since_hit = 0.0
		_give_way()
		struck.emit(global_position, body)


## Stops whatever it was doing. For kinds that move.
func _give_way() -> void:
	pass
