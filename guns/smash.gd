class_name Smash
## What something heavy and fast does to a cart. Unlike in a crash, one hit can take a part right off.

## How fast a part that is shot off flies along with the shot, in m/s.
const ALONG := 9.0
## How much of a push's distance from the balance point counts. With all of it, most carts would flip.
const LEVER := 0.35


## Hits one part. Returns how much of the power is left once it gives way, or 0 when it holds.
static func part(cart: Cart, index: int, power: float, way: Vector3, violence: float) -> float:
	var struck := cart.parts[index]
	if struck.parent < 0 or not struck.attached or cart.is_parked:
		return 0.0
	# A good seat helps against this too.
	var eased := struck.seat.keeps_in if struck.seat else 1.0
	var takes := struck.health * struck.strength * struck.toughness * eased
	cart.riders.check_arm(index, power, cart.linear_velocity)
	if not struck.cut(power / eased):
		return 0.0
	cart.breakage.break_off(index, cart.linear_velocity + way * ALONG, violence)
	return maxf(power - takes, 0.0)


## Hurts everything near a spot, and throws people who lie there. Whose they are doesn't matter.
static func around(carts: Array[Cart], at: Vector3, radius: float, power: float) -> void:
	for cart in carts:
		for index in cart.parts.size():
			var near := cart.parts[index]
			var gap := PartHits.closest(cart, near, at).distance_to(at)
			if near.attached and gap < radius:
				var away := (cart.to_global(near.at) - at).normalized()
				part(cart, index, power * (1.0 - gap / radius), away, 10.0)
	for body in people_near(carts[0].get_world_3d(), at, radius):
		body.linear_velocity += (body.global_position - at).normalized() * ALONG


## Pushes a cart without that counting as a hit.
static func shove(cart: Cart, push: Vector3, at: Vector3) -> void:
	if cart.is_parked:
		return
	var middle := cart.to_global(cart.center_of_mass)
	CartKnocks.shove(cart, push, middle.lerp(at, LEVER))


## Pieces of people who came off a cart.
static func people_near(world: World3D, at: Vector3, radius: float) -> Array[RigidBody3D]:
	var ball := SphereShape3D.new()
	ball.radius = radius
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = ball
	query.transform.origin = at
	query.collision_mask = Layers.PEOPLE
	var found: Array[RigidBody3D] = []
	for hit in world.direct_space_state.intersect_shape(query):
		if hit.collider is RigidBody3D and hit.collider.get_parent() is LimpBody:
			found.append(hit.collider)
	return found
