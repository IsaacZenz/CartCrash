class_name CartContacts
## Everything a cart is touching in one physics step.

class Touch:
	## Index of our part.
	var part: int
	var push: float
	## The other cart and its part, if it is a cart.
	var other: Cart
	var other_part := -1

var touches: Array[Touch] = []
var total_push := 0.0
## Where the hardest push is.
var where := Vector3.ZERO
var hit_cart := false


## The numbers of all contacts, always in the same order. The physics engine finds them with several
## processor threads at once, so it lists them in the order that those happen to finish. Adding them up
## in another order gives a slightly different hit, and then the same crash goes differently each time.
static func in_order(state: PhysicsDirectBodyState3D) -> Array[int]:
	var rows := []
	for i in state.get_contact_count():
		rows.append([state.get_contact_local_shape(i), state.get_contact_collider_shape(i),
			state.get_contact_collider_position(i), i])
	rows.sort()
	var order: Array[int] = []
	order.assign(rows.map(func(row: Array) -> int: return row[-1]))
	return order


static func read(cart: Cart, state: PhysicsDirectBodyState3D, order: Array[int]) -> CartContacts:
	var contacts := CartContacts.new()
	var strongest := 0.0
	for i in order:
		var touch := Touch.new()
		touch.push = state.get_contact_impulse(i).length()
		touch.part = cart.joins.part_of_shape(state.get_contact_local_shape(i))
		if touch.push <= 0.0 or touch.part < 0:
			continue
		touch.other = state.get_contact_collider_object(i) as Cart
		if touch.other:
			contacts.hit_cart = true
			touch.other_part = touch.other.joins.part_of_shape(state.get_contact_collider_shape(i))
		contacts.touches.append(touch)
		contacts.total_push += touch.push
		if touch.push > strongest:
			strongest = touch.push
			contacts.where = state.get_contact_collider_position(i)
	return contacts
