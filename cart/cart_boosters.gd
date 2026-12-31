class_name CartBoosters
## Pushes the cart along while its boosters burn. Each pushes the way it points, so a crooked one
## also turns the cart.

## Boosters stop helping at this speed, in m/s, and start to fade this far below it.
const MOST_SPEED := 40.0
const FADE := 12.0
## How much of a booster's distance from the balance point counts. At 1 a rocket up high would
## flip almost any cart.
const LEVER := 0.3

var _cart: Cart
## Seconds that each lit booster still has, by part.
var _left := {}


func _init(cart: Cart) -> void:
	_cart = cart


func light(part: CartPart) -> void:
	_left[part] = part.def.burn


func left(part: CartPart) -> float:
	return _left.get(part, 0.0)


func burn(delta: float) -> void:
	for part: CartPart in _left:
		_left[part] = maxf(_left[part] - delta, 0.0)


func push() -> void:
	for part: CartPart in _left:
		if part.attached and _left[part] > 0.0:
			var way := _cart.global_basis * (Basis.from_euler(part.tilt) * Vector3.FORWARD)
			var share := clampf((MOST_SPEED - _cart.linear_velocity.dot(way)) / FADE, 0.0, 1.0)
			var from := _cart.center_of_mass.lerp(part.at, LEVER)
			_cart.apply_force(way * part.def.push * share, _cart.global_basis * from)
