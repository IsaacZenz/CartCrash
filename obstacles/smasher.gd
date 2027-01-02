class_name Smasher
extends Obstacle
## Something big beside the road that stays where it is: a parked car or a light post. Hitting it
## smashes it, and takes most of a cart's speed. The cart bounces back toward the road, or it would
## sit against it for the rest of the ride.
##
## It isn't in Course.things, because it only moves when it is struck. Every computer shows that by itself.

## Slower than this (m/s) a cart only leans against it.
const REAL_HIT := 3.0
## The bounce, in metres per second.
const BACK_TO_ROAD := 5.0
const SPIN := 1.1
## Seconds it takes to give way.
const GIVES_IN := 0.45
## How far a car is shoved, and turned in radians.
const SHOVE := Vector3(1.7, 0.0, 1.2)
const SHOVE_TURN := 0.22

## Baked models by look, paint and state, because a street has dozens.
static var _meshes := {}

var is_smashed := false

var _paint: Color
var _look := MeshInstance3D.new()
## Where it stands before anyone hits it.
var _home := Transform3D.IDENTITY


func _init(kind: ObstacleDef, paint: Color, ground: Ground) -> void:
	super(kind, ground)
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	_paint = paint
	_look.position.y = -def.size.y / 2.0
	_look.mesh = _mesh(false)
	add_child(_look)


## Stands on its foot, tilted like the street if it is long.
func park(x: float, z: float, yaw: float, lies_flat: bool) -> void:
	var slope := Basis(Vector3.RIGHT, _ground.slope(x, z)) if lies_flat else Basis.IDENTITY
	_home.basis = slope * Basis(Vector3.UP, yaw)
	_home.origin = _ground.on_ground(x, z) + _home.basis.y * def.size.y / 2.0
	transform = _home


func step(delta: float, _gap: float) -> void:
	_since_hit += delta


## Shows it smashed by something that touched it here. On a friend's computer too.
func smash(at: Vector3) -> void:
	if is_smashed:
		return
	is_smashed = true
	_look.mesh = _mesh(true)
	var downhill := -signf(_home.origin.z)
	var give := _topple.bind(downhill) if def.topples else _slide.bind(downhill)
	if (_home.affine_inverse() * at).z > 0.0 and not def.topples:
		_look.rotation.y = PI
	create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN if def.topples else Tween.EASE_OUT) \
		.tween_method(give, 0.0, 1.0, GIVES_IN * (2.0 if def.topples else 1.0))


func _on_touched(body: Node) -> void:
	var cart := body as Cart
	if not cart or cart.is_parked or _since_hit < AGAIN:
		return
	var ahead := cart.damage.speed_before()
	if ahead.length() < REAL_HIT:
		return
	_since_hit = 0.0
	if not is_smashed:
		struck.emit(_touch_point(cart), cart)
	if def.topples:
		# It is on its way down, and out of the way.
		add_collision_exception_with(cart)
	_stop(cart, ahead)


func _stop(cart: Cart, ahead: Vector3) -> void:
	var to_road := signf(_ground.road_x(position.z) - position.x)
	var left := ahead * def.leaves + Vector3(to_road * BACK_TO_ROAD * (1.0 - def.leaves), 0.5, 0)
	cart.damage.slam(_touch_point(cart), ahead.length() * (1.0 - def.leaves), "obstacle")
	cart.linear_velocity = left
	cart.angular_velocity = Vector3.UP * SPIN * to_road * signf(ahead.z)
	cart.damage.expect(left)


func _touch_point(cart: Cart) -> Vector3:
	var near := _home.affine_inverse() * cart.global_position
	return _home * near.clamp(-def.size / 2.0, def.size / 2.0)


func _slide(share: float, downhill: float) -> void:
	var outward := signf(_home.origin.x)
	var at := _home.origin + Vector3(outward * SHOVE.x, 0, downhill * SHOVE.z) * share
	at.y += _ground.height(at.x, at.z) - _ground.height(_home.origin.x, _home.origin.z)
	transform = Transform3D(Basis(Vector3.UP, -outward * downhill * SHOVE_TURN * share) * _home.basis, at)


## Falls over from its foot, down the street and away from it.
func _topple(share: float, downhill: float) -> void:
	var way := Vector3(signf(_home.origin.x) * 0.6, 0, downhill).normalized()
	var flat := PI / 2.0 + absf(_ground.slope(_home.origin.x, _home.origin.z)) * 0.8
	var turn := Basis(Vector3.UP.cross(way), flat * share)
	var foot := _home.origin - _home.basis.y * def.size.y / 2.0
	transform = Transform3D(turn * _home.basis, foot + turn * (_home.origin - foot) + Vector3.UP * 0.1 * share)


func _mesh(smashed: bool) -> ArrayMesh:
	var key := [def.model, _paint, smashed]
	if not _meshes.has(key):
		_meshes[key] = Bake.mesh(load("res://obstacles/looks/%s.gd" % def.model).new(_paint, smashed))
	return _meshes[key]
