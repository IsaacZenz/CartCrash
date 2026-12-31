class_name CartWheels
## Rolls the cart. Each wheel is a spring that feels for the ground and grips it, wherever
## and at whatever angle it was put. A sideways one drags, and one that lies flat or is in
## the air does nothing.

const MAX_STEER := 0.42
const SPRING_TRAVEL := 0.28
const GRIP := 1.5
## The back slides out more easily than the front, which keeps the steering loose.
const REAR_GRIP := 0.62
## How far the cart wanders by itself at speed, as a share of full steering.
const WANDER := 0.3
## How quickly the wheels answer the driver. Lower is looser.
const RESPONSE := 3.2
## A wheel whose axle points up or down more than this (1 is straight) lies flat.
const FLAT := 0.75
## Wheels this far in front of the balance point steer fully. Nearer ones steer less.
const FULL_STEER := 0.6
## The springs are sized for a cart on this many wheels. More wheels share the work.
const USUAL_WHEELS := 4

var _cart: Cart
## Where the driver has the steering wheel, from -1 to 1.
var _angle := 0.0
## How far the cart pulls to a side by itself.
var _drift := 0.0
var _wander_clock := randf() * 100.0
## How many wheels were on the ground in the last step.
var _touching := USUAL_WHEELS
## Straight away from the ground under the cart.
var _ground_up := Vector3.UP


func _init(cart: Cart) -> void:
	_cart = cart


func roll(delta: float) -> void:
	_steer(delta)
	_ground_up = _feel_slope()
	var share := _cart.mass / maxi(_touching, USUAL_WHEELS)
	_touching = 0
	for p in _cart.parts:
		if p.attached and p.is_wheel():
			_roll_wheel(p, share, delta)


func _feel_slope() -> Vector3:
	var middle := _cart.to_global(_cart.center_of_mass)
	var ground := _feel(middle + Vector3.UP, middle + Vector3.DOWN * 4.0)
	return Vector3.UP if ground.is_empty() else ground.normal


func _feel(from: Vector3, to: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to, Layers.GROUND)
	return _cart.get_world_3d().direct_space_state.intersect_ray(query)


## The steering is slow to answer and never quite straight, more so at speed.
func _steer(delta: float) -> void:
	_wander_clock += delta
	var wander := sin(_wander_clock * 1.7) * 0.6 + sin(_wander_clock * 3.9 + 1.0) * 0.4
	var wanted := _cart.steer * _steering() if _cart.has_driver() else 0.0
	var pull := wander * WANDER * clampf(_cart.linear_velocity.length() / 18.0, 0.0, 1.0)
	_angle = lerpf(_angle, wanted, 1.0 - exp(-delta * RESPONSE))
	_drift = lerpf(_drift, pull, 1.0 - exp(-delta * RESPONSE))


## Once the steering wheel breaks off, there is nothing left to steer with.
func _steering() -> float:
	for p in _cart.parts:
		if p.attached and p.def.is_steering():
			return p.def.steering
	return 0.0


## How much a wheel this far from the front steers, from 0 to 1. Those in the back don't.
static func share_of_steering(balance_z: float, z: float) -> float:
	return clampf((balance_z - z) / FULL_STEER, 0.0, 1.0)


func _roll_wheel(p: CartPart, share: float, delta: float) -> void:
	# Steer less at speed, so a twitch at full pace doesn't spin the cart.
	var most := MAX_STEER / (1.0 + _cart.linear_velocity.length() * 0.07)
	var ahead := share_of_steering(_cart.center_of_mass.z, p.at.z)
	var mount := Basis(Vector3.UP, -(_angle * p.def.turning + _drift) * most * ahead) * Basis.from_euler(p.tilt)
	var axle := _cart.global_basis * mount.x
	# The lowest point of the rim is straight down, as far as the wheel can face that way.
	var up := _ground_up.slide(axle)
	var sag := Vector3.ZERO
	if absf(axle.dot(_ground_up)) < FLAT:
		up = up.normalized()
		var radius := p.def.size.y / 2.0
		var hub := _cart.to_global(p.at)
		var top := hub + up * 0.3
		var ground := _feel(top, hub - up * (radius + SPRING_TRAVEL * 0.5))
		if not ground.is_empty():
			var drop := top.distance_to(ground.position) - 0.3 - radius
			_push_from_ground(p, ground, drop, axle, up, share, delta)
			_touching += 1
			sag = _cart.global_basis.inverse() * up * -drop
	p.sag = p.sag.lerp(sag, 1.0 - exp(-delta * 30.0))
	p.visual.position = p.at + p.sag
	p.visual.basis = mount * Basis(Vector3.RIGHT, p.spin) * Basis(Vector3.UP, p.def.wobble)


func _push_from_ground(
	p: CartPart, ground: Dictionary, drop: float, axle: Vector3, up: Vector3, share: float, delta: float
) -> void:
	var offset: Vector3 = ground.position - _cart.global_position
	var from_center: Vector3 = ground.position - _cart.to_global(_cart.center_of_mass)
	var velocity := _cart.linear_velocity + _cart.angular_velocity.cross(from_center)

	var squash := SPRING_TRAVEL * 0.5 - drop
	var press := clampf(share * (squash * 90.0 - velocity.dot(up) * 9.0), 0.0, share * 60.0)
	_cart.apply_force(up * press, offset)

	var forward := up.cross(axle).slide(ground.normal).normalized()
	var side := forward.cross(ground.normal).normalized()
	var rolling := velocity.dot(forward)
	var drag := -rolling * share * 0.012
	if _cart.braking and _cart.has_driver():
		drag -= signf(rolling) * minf(absf(rolling) * share / delta * 0.2, press * 0.7)
	var push := -side * velocity.dot(side) * share / delta * 0.25 + forward * drag
	var is_front := p.at.z < _cart.center_of_mass.z
	var grip := GRIP * p.def.grip * (1.0 if is_front else REAR_GRIP)
	# Applied near the balance point height, which keeps turns from tipping the cart.
	_cart.apply_force(push.limit_length(press * grip), offset + _cart.global_basis.y * 0.4)
	p.spin -= rolling / p.def.size.y * 2.0 * delta
