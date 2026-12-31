class_name CartLean
## Lets each friend throw their weight to one side, to keep the cart from tipping.

## Turning push at full lean, in newton metres. About three times what a person really has.
const PUSH := 330.0
## How far the body tilts, in radians.
const TILT := 0.55
## How quickly they shift over.
const SPEED := 6.0

var _cart: Cart
## How far each one leans now, by seat.
var _now := {}


func _init(cart: Cart) -> void:
	_cart = cart


func shift(delta: float) -> void:
	for p in _cart.parts:
		# On a platform, the same keys turn that.
		if Crew.is_passenger(p.type) and p.attached and not _cart.swivel.is_manned_by(p.type):
			var now := move_toward(_now.get(p.type, 0.0), _cart.lean_of(p.type), delta * SPEED)
			_now[p.type] = now
			p.visual.rotation.z = p.tilt.z - now * TILT
			_cart.apply_torque(-_cart.global_basis.z * now * PUSH)
