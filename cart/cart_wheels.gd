class_name CartWheels
## Rolls the cart. Each wheel is a spring that feels for the ground and grips it.

const MAX_STEER := 0.42
const SPRING_TRAVEL := 0.28
const GRIP := 1.5
## The back slides out more easily than the front, which keeps the steering loose.
const REAR_GRIP := 0.62
## How far the cart wanders by itself at speed, as a share of full steering.
const WANDER := 0.3
## How quickly the wheels answer the driver. Lower is looser.
const RESPONSE := 3.2

var _cart: Cart
var _angle := 0.0
var _wander_clock := randf() * 100.0


func _init(cart: Cart) -> void:
	_cart = cart


func roll(delta: float) -> void:
	_steer(delta)
	for p in _cart.parts:
		if p.attached and p.is_wheel():
			_roll_wheel(p, delta)


## The steering is slow to answer and never quite straight, more so at speed.
func _steer(delta: float) -> void:
	_wander_clock += delta
	var wander := sin(_wander_clock * 1.7) * 0.6 + sin(_wander_clock * 3.9 + 1.0) * 0.4
	var wanted := _cart.steer * _steering() if _cart.has_driver() else 0.0
	wanted += wander * WANDER * clampf(_cart.linear_velocity.length() / 18.0, 0.0, 1.0)
	_angle = lerpf(_angle, wanted, 1.0 - exp(-delta * RESPONSE))


## Better steering is an upgrade, so the best part still on the cart decides.
func _steering() -> float:
	var best := 0.0
	for p in _cart.parts:
		if p.attached:
			best = maxf(best, p.def.steering)
	return best


func _roll_wheel(p: CartPart, delta: float) -> void:
	var is_front := p.at.z < 0.0
	# Steer less at speed, so a twitch at full pace doesn't spin the cart.
	var angle := _angle * MAX_STEER / (1.0 + _cart.linear_velocity.length() * 0.07) if is_front else 0.0
	var radius := p.def.size.y / 2.0
	var up := _cart.global_basis.y
	var hub := _cart.to_global(p.at)
	var top := hub + up * 0.3
	var query := PhysicsRayQueryParameters3D.create(top, hub - up * (radius + SPRING_TRAVEL * 0.5), Layers.GROUND)
	var ground := _cart.get_world_3d().direct_space_state.intersect_ray(query)
	var drop := SPRING_TRAVEL * 0.5
	if not ground.is_empty():
		drop = top.distance_to(ground.position) - 0.3 - radius
		_push_from_ground(p, ground, drop, angle, delta)
	p.visual.position = p.at - Vector3(0, drop, 0)
	p.visual.basis = Basis(Vector3.UP, -angle) * Basis(Vector3.RIGHT, p.spin) * Basis(Vector3.UP, p.def.wobble)


func _push_from_ground(p: CartPart, ground: Dictionary, drop: float, angle: float, delta: float) -> void:
	var up := _cart.global_basis.y
	var offset: Vector3 = ground.position - _cart.global_position
	var from_center: Vector3 = ground.position - _cart.to_global(_cart.center_of_mass)
	var velocity := _cart.linear_velocity + _cart.angular_velocity.cross(from_center)
	var share := _cart.mass / 4.0

	var squash := SPRING_TRAVEL * 0.5 - drop
	var press := clampf(share * (squash * 90.0 - velocity.dot(up) * 9.0), 0.0, share * 60.0)
	_cart.apply_force(up * press, offset)

	var forward := (-_cart.global_basis.z).rotated(up, -angle).slide(ground.normal).normalized()
	var side := forward.cross(ground.normal).normalized()
	var rolling := velocity.dot(forward)
	var drag := -rolling * share * 0.012
	if _cart.braking and _cart.has_driver():
		drag -= signf(rolling) * minf(absf(rolling) * share / delta * 0.2, press * 0.7)
	var push := -side * velocity.dot(side) * share / delta * 0.25 + forward * drag
	var grip := GRIP * p.def.grip * (1.0 if p.at.z < 0.0 else REAR_GRIP)
	# Applied near the balance point height, which keeps turns from tipping the cart.
	_cart.apply_force(push.limit_length(press * grip), offset + up * 0.4)
	p.spin -= rolling / p.def.size.y * 2.0 * delta
