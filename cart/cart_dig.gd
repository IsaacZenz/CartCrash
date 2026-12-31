class_name CartDig
## Slows a cart down when something other than its wheels scrapes the dirt, so a nose that
## hangs down digs in instead of sliding along.

## Extra grip of dirt on a scraping part. Higher stops a cart sooner.
const DIG := 0.7
## Slower than this (m/s) it only fades out, so a cart can come to rest.
const SLOW := 1.5


static func scrape(cart: Cart, state: PhysicsDirectBodyState3D) -> void:
	for i in state.get_contact_count():
		if state.get_contact_collider_object(i) is not StaticBody3D:
			continue
		var part := cart.joins.part_of_shape(state.get_contact_local_shape(i))
		if part < 0 or cart.parts[part].is_wheel():
			continue
		var velocity := state.get_contact_local_velocity_at_position(i)
		var along := velocity.slide(state.get_contact_local_normal(i))
		var push := state.get_contact_impulse(i).length() / state.step * DIG
		var at := state.get_contact_local_position(i) - state.transform.origin
		state.apply_force(-along / maxf(along.length(), SLOW) * push, at)
