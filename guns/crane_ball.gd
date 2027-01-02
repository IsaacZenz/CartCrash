class_name CraneBall
extends Node3D
## The ball on the chain of a crane. It swings by itself: turning the platform, and every jolt of the
## cart, moves the end of the crane, and the ball comes along. It hurts whatever it hits, your own cart
## included.

const RADIUS := 0.3
const COLOR := Color("3b3e42")
## Kilograms behind a hit. The ball itself is part of what the crane weighs.
const HEFT := 170.0
## Slower than this (m/s) it does nothing.
const HARMLESS := 2.0
## How much of its speed is left after a hit, the other way.
const BOUNCE := 0.35
## The share of its speed that the air takes every second.
const AIR := 0.12
const FASTEST := 30.0
## How much of a hit shoves the cart. The rest goes into the part.
const SHOVE := 0.5
const GRAVITY := 9.8

var velocity := Vector3.ZERO

var _guns: Guns
var _cart: Cart
var _crane: CartPart
var _last_hook := Vector3.ZERO


func _init(guns: Guns, cart: Cart, crane: CartPart) -> void:
	_guns = guns
	_cart = cart
	_crane = crane
	add_child(Meshes.ball(RADIUS, COLOR, Vector3.ZERO, "metal"))
	add_child(Meshes.ring(0.08, 0.025, COLOR.lightened(0.2), Vector3(0, RADIUS + 0.02, 0), "metal"))
	# The model has a ball of its own, for in the shop and for once the crane is broken.
	crane.visual.get_node("Ball").visible = false


func _ready() -> void:
	_last_hook = _hook()
	global_position = _last_hook + Vector3.DOWN * _crane.def.ball_rope
	add_child(RopeLook.new(_crane, self, _cart.context.ground, true))
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	visible = _crane.attached
	if not visible or not _guns.decides:
		return
	_swing(delta)
	if not _cart.is_parked:
		_hit_carts()
		_hit_people()


func _hook() -> Vector3:
	return PartHits.place(_cart, _crane) * _crane.def.muzzle


func _swing(delta: float) -> void:
	var hook := _hook()
	var hook_speed := (hook - _last_hook) / delta
	_last_hook = hook
	velocity += Vector3.DOWN * GRAVITY * delta
	velocity = (velocity * (1.0 - AIR * delta)).limit_length(FASTEST)
	var next := global_position + velocity * delta
	var out := next - hook
	if out.length() > _crane.def.ball_rope:
		# The chain is tight, so it can't go any further out.
		out = out.normalized()
		next = hook + out * _crane.def.ball_rope
		velocity -= out * maxf((velocity - hook_speed).dot(out), 0.0)
	var ground := _cart.context.ground.height(next.x, next.z) + RADIUS
	if next.y < ground:
		next.y = ground
		velocity.y = maxf(velocity.y, 0.0)
	global_position = next


func _hit_carts() -> void:
	for cart in _guns.carts:
		if cart.is_parked or cart.global_position.distance_to(global_position) > PartHits.FAR:
			continue
		for index in cart.parts.size():
			var part := cart.parts[index]
			if part == _crane or not part.attached:
				continue
			var spot := PartHits.closest(cart, part, global_position)
			if spot.distance_to(global_position) < RADIUS:
				_hit(cart, index, spot)


func _hit(cart: Cart, index: int, at: Vector3) -> void:
	var middle := cart.to_global(cart.parts[index].at)
	var away := (global_position - at if global_position.distance_to(at) > 0.01 else global_position - middle).normalized()
	var there := cart.linear_velocity + cart.angular_velocity.cross(at - cart.to_global(cart.center_of_mass))
	var coming := -(velocity - there).dot(away)
	if coming <= 0.0:
		return
	velocity += away * coming * (1.0 + BOUNCE)
	global_position = at + away * RADIUS
	if coming < HARMLESS:
		return
	CartDamage.apply(Blow.new(cart, index, Blow.Kind.IMPACT, "crane", coming * HEFT, coming))
	Smash.shove(cart, -away * coming * HEFT * SHOVE, at)
	_guns.struck.emit(at, clampf(coming / 12.0, 0.2, 1.0))
	# Hitting yourself isn't the crash.
	(cart.bumped if cart == _cart else cart.crashed).emit(at, coming)


func _hit_people() -> void:
	if velocity.length() > HARMLESS:
		for body in Smash.people_near(get_world_3d(), global_position, RADIUS):
			body.linear_velocity = velocity
