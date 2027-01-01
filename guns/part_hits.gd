class_name PartHits
## Finds which part of a cart something touches. Physics could do this too, but not for the cart that
## something belongs to, because it would have to leave out a single part.

## Nothing on a cart is further from its middle than this, in metres.
const FAR := 8.0


## The part as a box in the world.
static func place(cart: Cart, part: CartPart) -> Transform3D:
	return cart.global_transform * Transform3D(Basis.from_euler(part.tilt), part.at)


## Half the size of what can be hit. People are thinner than their box.
static func half(part: CartPart) -> Vector3:
	return part.def.size / 2.0 * (FitRules.PERSON if part.is_rider() else 1.0)


## The first part on the way from one spot to another, as [index, where], or [] if the way is free.
static func first(cart: Cart, from: Vector3, to: Vector3, radius: float, skip: Array[CartPart]) -> Array:
	var found := []
	if from.distance_to(cart.global_position) > FAR + from.distance_to(to):
		return found
	var least := INF
	for index in cart.parts.size():
		var part := cart.parts[index]
		if not part.attached or part in skip:
			continue
		var into := place(cart, part).affine_inverse()
		var reach := half(part) + Vector3.ONE * radius
		var spot: Variant = AABB(-reach, reach * 2.0).intersects_segment(into * from, into * to)
		if spot != null and (into * from).distance_to(spot) < least:
			least = (into * from).distance_to(spot)
			found = [index, into.affine_inverse() * spot]
	return found


## The spot on this part that is closest to another spot.
static func closest(cart: Cart, part: CartPart, to: Vector3) -> Vector3:
	var box := place(cart, part)
	var reach := half(part)
	return box * (box.affine_inverse() * to).clamp(-reach, reach)
