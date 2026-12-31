class_name CartHubs
## Turns spikes that are stuck on a wheel along with it. Only what you see turns: what they hit is
## judged as if they stood still, because moving solid shapes every step is slow.


static func is_on_wheel(cart: Cart, part: CartPart) -> bool:
	return part.def.turns_with_wheel and part.parent >= 0 and cart.parts[part.parent].is_wheel()


static func turn(cart: Cart) -> void:
	for part in cart.parts:
		if part.attached and is_on_wheel(cart, part):
			var wheel := cart.parts[part.parent]
			part.visual.transform = wheel.visual.transform * _mount(wheel).affine_inverse() * _mount(part)


## Where a part was stuck on.
static func _mount(part: CartPart) -> Transform3D:
	return Transform3D(Basis.from_euler(part.tilt), part.at)
