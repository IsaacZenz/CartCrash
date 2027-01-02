class_name DisplayCart
extends RefCounted
## The cart as it stands on the deck: frozen in place, and easy to point at.


static func make(plan: Array[PlannedPart], height: float, context: RunContext) -> Cart:
	var cart := Cart.new(plan, Teams.mine, Teams.BLUE_TRIM, context)
	cart.freeze = true
	cart.contact_monitor = false
	cart.position.y = height
	for part in cart.parts:
		if part.is_wheel():
			# On the road a wheel's solid part is smaller, but here you want to hit what you see.
			part.shape.shape.size = part.def.size
	return cart
