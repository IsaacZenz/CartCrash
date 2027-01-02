class_name CartPlatform
## One swivel platform with a friend on it. Turns it with everything on it. What it does to another
## cart is up to CartKnocks.

## How fast it turns with A or D held, in radians per second.
const SPEED := 3.2
## With more on it than this, in kilograms, it turns slower: twice the weight, half the speed.
const LIGHT := 62.0
const SLOWEST := 0.4
## How quickly it gets there, in radians per second, every second.
const PICK_UP := 14.0
## Slower than this it doesn't hurt anyone.
const HARMLESS := 1.5
## How much of its speed is left, the other way, after it hit something.
const BOUNCE := 0.4
## How much is left after something on it chopped right through.
const THROUGH := 0.75

var _cart: Cart
var _platform: CartPart
var _friend: CartPart
## Everything that turns, the platform included.
var _parts: Array[CartPart] = []
var _sweep: CartSweep
## Its speed with everything on it.
var _speed := SPEED
var _angle := 0.0
var _rate := 0.0


func _init(cart: Cart, platform: CartPart, friend: CartPart) -> void:
	_cart = cart
	_platform = platform
	_friend = friend
	for i in cart.joins.hanging_from(cart.parts.find(_platform)):
		_parts.append(cart.parts[i])
	var load := 0.0
	for part in _parts:
		load += 0.0 if part.is_rider() else part.def.mass
	_speed *= clampf(LIGHT / load, SLOWEST, 1.0)
	_sweep = CartSweep.new(cart, _parts, _platform, _friend)


## Whether there is someone who can turn it.
func is_manned() -> bool:
	return _platform.attached and _friend.attached


func is_manned_by(seat: String) -> bool:
	return is_manned() and _friend.type == seat


## Where whoever turns it sits, from Crew.SEATS.
func seat() -> String:
	return _friend.type


func has(part: CartPart) -> bool:
	return part in _parts


func turn(delta: float) -> void:
	if not is_manned():
		_rate = 0.0
		return
	_rate = move_toward(_rate, -_cart.lean_of(_friend.type) * _speed, delta * PICK_UP)
	if not _rate:
		return
	var next := wrapf(_angle + _rate * delta, -PI, PI)
	var hit := _sweep.find(_place_at(next) * _place_at(_angle).affine_inverse())
	if hit:
		_hit_ourselves(hit[0], hit[1])
		return
	_angle = next
	_swing(_place_at(_angle))
	CartBalance.update(_cart)


## On a friend's computer: only the platform itself is told where to be, and the rest goes along. Also
## without anyone on it, because word of where it stopped may come after word that they were thrown out.
func follow() -> void:
	if _platform.attached:
		_swing(_platform.visual.transform)


## How fast this part moves at a spot because of the turning, in the world.
## Your friend's knees and the round edge of the platform don't count.
func speed_at(part: CartPart, spot: Vector3) -> Vector3:
	if absf(_rate) < HARMLESS or part not in _parts or not part.attached or part in [_platform, _friend]:
		return Vector3.ZERO
	var axle := _cart.global_basis * _platform.rest().basis.y
	return (axle * _rate).cross(spot - _cart.to_global(_platform.at))


## It hit something and swings back. That also keeps it from hitting again right away.
func bounce() -> void:
	_rate = clampf(-_rate * BOUNCE, -HARMLESS * 0.9, HARMLESS * 0.9)


## It chopped something off and goes on.
func go_through() -> void:
	_rate *= THROUGH


## Your own cart and people take a knock like anyone else's.
func _hit_ourselves(part: CartPart, other: CartPart) -> void:
	var at := _cart.to_global(part.at.lerp(other.at, 0.5))
	var speed := speed_at(part, at)
	if speed:
		if CartKnocks.bump(_cart, _cart.parts.find(part), _cart.parts.find(other), at, speed):
			go_through()
		else:
			bounce()
	else:
		_rate = 0.0


func _place_at(angle: float) -> Transform3D:
	return _platform.rest() * Transform3D(Basis(Vector3.UP, angle))


func _swing(platform_now: Transform3D) -> void:
	var swing := platform_now * _platform.rest().affine_inverse()
	for part in _parts:
		if part.attached:
			part.swing_to(swing)
