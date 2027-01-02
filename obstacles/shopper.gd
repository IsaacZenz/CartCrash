class_name Shopper
extends Obstacle
## Walks behind a stroller, and jumps clear when a cart gets close. Nothing can hit them.

## Seconds before a cart arrives that they jump, and how far aside a cart has to be to stay calm.
const NERVES := 1.0
const NEAR := 3.5
const JUMP := Vector3(0, 3.2, 0)
const LEAP := 6.0
const BEHIND := 1.0
const GRAVITY := 9.8
const LYING := 2.5

## What they push.
var stroller: Crosser
var carts: Array[Cart] = []

var _flight := Vector3.ZERO
var _jumped := INF


func _init(kind: ObstacleDef, on: Ground) -> void:
	super(kind, on)
	collision_layer = 0
	collision_mask = 0
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC


func follow(pushed: Crosser) -> void:
	stroller = pushed
	position = _behind()
	basis = stroller.basis


func step(delta: float, _gap: float) -> void:
	if _jumped < INF:
		_fly(delta)
	elif carts.any(_is_coming) or stroller._since_hit < INF:
		_jumped = 0.0
		_flight = JUMP + Vector3(-stroller.way * LEAP, 0, 0)
	else:
		position = _behind()


func _is_coming(cart: Cart) -> bool:
	var gap := position - cart.global_position
	var closing := cart.linear_velocity.dot(gap.normalized())
	return closing > 2.0 and gap.length() < closing * NERVES and absf(gap.x) < NEAR


func _fly(delta: float) -> void:
	_jumped += delta
	_flight.y -= GRAVITY * delta
	position += _flight * delta
	var ground := _ground.height(position.x, position.z)
	var is_lying := _jumped < LYING
	var low := 0.25 if is_lying else def.size.y / 2.0
	if position.y < ground + low:
		position.y = lerpf(position.y, ground + low, 0.2) if not is_lying else ground + low
		_flight = Vector3.ZERO
	# Arms first, flat on their belly, and up again later.
	var tilt := Basis(Vector3.RIGHT, -PI / 2.0 if is_lying else 0.0)
	var want := Basis(Vector3.UP, PI / 2.0 * stroller.way) * tilt
	basis = basis.orthonormalized().slerp(want, 1.0 - exp(-delta * 7.0))


func _behind() -> Vector3:
	var x := stroller.position.x - stroller.way * BEHIND
	return _ground.on_ground(x, stroller.position.z) + Vector3.UP * def.size.y / 2.0
