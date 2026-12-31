class_name CartLean
## Lets the passenger throw their weight to one side, to keep the cart from tipping.

## Turning push at full lean, in newton metres. About three times what a person really has.
const PUSH := 330.0
## How far the body tilts, in radians.
const TILT := 0.55
## How quickly they shift over.
const SPEED := 6.0

var _cart: Cart
var _now := 0.0


func _init(cart: Cart) -> void:
	_cart = cart


func shift(delta: float) -> void:
	if _cart.swivel.is_manned():
		# The same keys turn the platform.
		return
	for p in _cart.parts:
		if p.type == "passenger" and p.attached:
			_now = move_toward(_now, _cart.lean, delta * SPEED)
			p.visual.rotation.z = p.tilt.z - _now * TILT
			_cart.apply_torque(-_cart.global_basis.z * _now * PUSH)
