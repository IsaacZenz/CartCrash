class_name Obstacle
extends RigidBody3D
## Something on the road. This kind stands still until it is hit. Others are in Crosser, Roller
## and LogSwing. The host moves them, and on a friend's computer they only go where the host says.

## A cart ran into it.
signal struck(at: Vector3, cart: Cart)

## Physics only starts when a cart is this close, in metres. Until then it can't slide away.
const WAKE := 7.0
## Seconds before the same thing counts as hit again.
const AGAIN := 1.0
const RISE_SPEED := 4.0
## Something this heavy, in kg, pushes a cart aside the most.
const HEAVY := 60.0
## How much a hit turns a cart off its course, in radians: for something light and for something heavy.
const LEAST_TURN := 0.05
const MOST_TURN := 0.12
## The share of its speed a cart loses: again light and heavy.
const LEAST_LOSS := 0.02
const MOST_LOSS := 0.22
## How fast the cart keeps turning after that, in radians per second for each radian.
const SWERVE := 5.0
## How it flies off, in metres per second: to the side, and up.
const FLING_ASIDE := 5.0
const FLING_UP := 3.5
## And the share of the cart's speed it takes along.
const FLING_ALONG := 0.9

var def: ObstacleDef
var _ground: Ground
## Seconds since it was last hit.
var _since_hit := INF
var _is_rising := false
## Carts that go through it for a moment, because they just hit it.
var _passing: Array[Cart] = []


func _init(kind: ObstacleDef, ground: Ground) -> void:
	def = kind
	_ground = ground
	mass = def.mass
	collision_layer = Layers.DEBRIS
	collision_mask = Layers.GROUND | Layers.CARTS | Layers.DEBRIS | Layers.PEOPLE
	freeze = true
	contact_monitor = true
	# Its corners on the ground count too, and must not crowd out the cart.
	max_contacts_reported = 16
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.9
	var shape := CollisionShape3D.new()
	shape.shape = _make_shape()
	add_child(shape)
	if def.look:
		var look: Node3D = load("res://obstacles/looks/%s.gd" % def.look).new()
		look.position.y = 0.0 if def.is_round else -def.size.y / 2.0
		add_child(look)
	body_entered.connect(_on_touched)


## Puts it on the ground, facing along `yaw`.
func stand(x: float, z: float, yaw: float) -> void:
	position = _ground.on_ground(x, z) + Vector3.UP * (def.size.y / 2.0 + 0.02)
	basis = Basis(Vector3.UP, yaw)


## One step, on the host. `gap` is how far the nearest cart is.
func step(delta: float, gap: float) -> void:
	_since_hit += delta
	_wake(gap)
	_block_again(gap)
	if def.gets_up and _since_hit < INF and _since_hit > def.gets_up and gap > WAKE:
		_rise(delta)


## Anything frozen is as hard as a wall, so it has to move freely before a cart gets there.
func _wake(gap: float) -> void:
	if freeze and gap < WAKE:
		freeze = false
		_is_rising = false


## Turns upright again, standing on the ground.
func _rise(delta: float) -> void:
	if not _is_rising:
		_is_rising = true
		freeze = true
		freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	var ground := _ground.on_ground(global_position.x, global_position.z)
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
	if body is Cart and body not in _passing:
		if _since_hit > AGAIN:
			struck.emit(global_position, body)
		_since_hit = 0.0
		_give_way()
		if not body.is_parked:
			_fly_off(body)


## Knocks both off their course. They don't touch again for a moment, or it would get stuck under
## the floor and stop the cart dead.
func _fly_off(cart: Cart) -> void:
	_passing.append(cart)
	add_collision_exception_with(cart)
	var ahead := cart.damage.speed_before()
	var right := ahead.cross(Vector3.UP).normalized()
	var side := 1.0 if (global_position - cart.global_position).dot(right) > 0.0 else -1.0
	var weight := minf(mass / HEAVY, 1.0)
	var turn := side * lerpf(LEAST_TURN, MOST_TURN, weight)
	cart.linear_velocity = ahead.rotated(Vector3.UP, turn) * (1.0 - lerpf(LEAST_LOSS, MOST_LOSS, weight))
	cart.angular_velocity += Vector3.UP * turn * SWERVE
	# Turning isn't a hit. Losing speed is, and wears parts down.
	cart.damage.expect(ahead.rotated(Vector3.UP, turn))
	linear_velocity = ahead * FLING_ALONG + right * side * FLING_ASIDE + Vector3.UP * FLING_UP


func _block_again(gap: float) -> void:
	if _since_hit < AGAIN or gap < WAKE:
		return
	for cart in _passing:
		if is_instance_valid(cart):
			remove_collision_exception_with(cart)
	_passing.clear()


## Stops whatever it was doing. For kinds that move.
func _give_way() -> void:
	pass
