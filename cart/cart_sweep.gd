class_name CartSweep
## Finds what a swivel platform is about to swing into on its own cart. Physics can't tell, because
## a cart is one body and doesn't bump into itself.

## People are thinner than their box, the same as in FitRules.
const PERSON := FitRules.PERSON

var _cart: Cart
## What swings and can hit something, and everything that stays put.
var _swinging: Array[CartPart] = []
var _still: Array[CartPart] = []


func _init(cart: Cart, on_platform: Array[CartPart], platform: CartPart, friend: CartPart) -> void:
	_cart = cart
	_swinging = on_platform.filter(func(part: CartPart) -> bool: return part not in [platform, friend])
	_still = cart.parts.filter(func(part: CartPart) -> bool: return part not in on_platform)


## The first pair that would touch after this turn but doesn't yet, as [what swings, what it hits].
## Empty when the way is free. What touches from the start was built that way, so it can slide.
func find(turn: Transform3D) -> Array[CartPart]:
	for part in _swinging:
		if not part.attached:
			continue
		var now := _place(part)
		var half := _half(part)
		for other in _still:
			if not other.attached:
				continue
			var there := _place(other)
			if Boxes.overlap(turn * now, half, there, _half(other)) and not Boxes.overlap(now, half, there, _half(other)):
				return [part, other]
	return []


func _place(part: CartPart) -> Transform3D:
	return Transform3D(Basis.from_euler(part.tilt), part.at)


func _half(part: CartPart) -> Vector3:
	return part.def.size / 2.0 * (PERSON if part.is_rider() else 1.0)
