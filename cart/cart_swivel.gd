class_name CartSwivel
## Turns the platform your friend sits on, with everything on it. What it does to another cart is
## up to CartKnocks. With nobody but the driver aboard, every platform stays as it was built.

## How fast it turns with A or D held, in radians per second.
const SPEED := 3.2
## How quickly it gets there, in radians per second, every second.
const PICK_UP := 14.0
## Slower than this it doesn't hurt anyone.
const HARMLESS := 1.5
## How much of its speed is left, the other way, after it hit something.
const BOUNCE := 0.4

var _cart: Cart
var _platform: CartPart
var _friend: CartPart
## Everything that turns, the platform included.
var _parts: Array[CartPart] = []
var _angle := 0.0
var _rate := 0.0


func _init(cart: Cart) -> void:
	_cart = cart
	for part in cart.parts:
		if part.type == "passenger":
			_friend = part
	var up := _friend
	while up and not up.def.is_swivel():
		up = cart.parts[up.parent] if up.parent >= 0 else null
	_platform = up
	if _platform:
		for i in cart.joins.hanging_from(cart.parts.find(_platform)):
			_parts.append(cart.parts[i])


## Whether there is someone who can turn it.
func is_manned() -> bool:
	return _platform != null and _platform.attached and _friend.attached


func turn(delta: float) -> void:
	if not is_manned():
		_rate = 0.0
		return
	_rate = move_toward(_rate, -_cart.lean * SPEED, delta * PICK_UP)
	if _rate:
		_angle = wrapf(_angle + _rate * delta, -PI, PI)
		_swing(_platform.rest() * Transform3D(Basis(Vector3.UP, _angle)))
		CartBalance.update(_cart)


## On a friend's computer: only the platform itself is told where to be, and the rest goes along.
func follow() -> void:
	if is_manned():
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


func _swing(platform_now: Transform3D) -> void:
	var swing := platform_now * _platform.rest().affine_inverse()
	for part in _parts:
		if part.attached:
			part.swing_to(swing)
