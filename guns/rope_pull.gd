class_name RopePull
extends RefCounted
## The rope between a harpoon gun and its harpoon. Once that sticks in something, the rope never gives
## back what it took in, so the two can't get away from each other any more. Either the part it is stuck in
## tears off, or both carts are tied together. Nobody can cut it loose, by Isaac's decision.

## Metres of rope.
const MOST := 45.0
const LEAST := 2.5
## Metres of rope that the gun winds in every second.
const WIND := 4.0
## How hard it can pull, in newtons.
const STRONGEST := 14000.0
## How springy it is: how often it would bounce in 2 pi seconds, and how much of that is taken out.
const SPRING := 12.0
const DAMPING := 0.5
## How much of the pull wears down what it is tied to.
const TEAR := 0.3

var _cart: Cart
var _gun: CartPart
var _harpoon: Shell
## Null while it flies or drags over the ground.
var _end: RopeEnd
var _length := MOST


func _init(cart: Cart, gun: CartPart, harpoon: Shell) -> void:
	_cart = cart
	_gun = gun
	_harpoon = harpoon


func stick(cart: Cart, part: CartPart, place: Transform3D) -> void:
	_end = RopeEnd.new(cart, part, place)
	_harpoon.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	_harpoon.freeze = true


## How far it is from the gun, for tests.
func length() -> float:
	return _length


## What the harpoon is stuck in now: a cart, loose parts or a piece of a person. Null for nothing.
func holds() -> RigidBody3D:
	return _end.body if _end and _end.is_there() else null


func pull(delta: float) -> void:
	if _end:
		if not _end.is_there():
			_drop()
		else:
			_harpoon.global_transform = _end.place()
	# A gun that broke off lets go, and after the crash nothing pulls any more.
	if not _gun.attached or _cart.is_parked:
		return
	var from := PartHits.place(_cart, _gun) * _gun.def.muzzle
	var way := _harpoon.global_position - from
	var gap := way.length()
	if _end:
		_length = maxf(minf(_length, gap) - WIND * delta, LEAST)
	if gap <= _length:
		return
	way /= gap
	var body: RigidBody3D = _end.body if _end else _harpoon
	if body == _cart:
		return
	# Springs on something light would shake it to pieces, so they are as stiff as the two are heavy.
	var weight := 1.0 / (1.0 / _cart.mass + 1.0 / body.mass)
	var parting := (body.linear_velocity - _cart.linear_velocity).dot(way)
	var force := weight * SPRING * ((gap - _length) * SPRING + parting * 2.0 * DAMPING)
	force = clampf(force, 0.0, STRONGEST)
	var middle := _cart.global_basis * _cart.center_of_mass
	_cart.apply_force(way * force, middle.lerp(from - _cart.global_position, Smash.LEVER))
	if _end:
		_end.pull(-way * force)
		_end.tear(force * TEAR * delta)
	else:
		_harpoon.apply_central_force(-way * force)


## What it was stuck in is gone.
func _drop() -> void:
	_end = null
	_length = MOST
	_harpoon.freeze = false
