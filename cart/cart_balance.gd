class_name CartBalance
## Works out a cart's weight and balance point from the parts still on it.


static func update(cart: Cart) -> void:
	var total := 0.0
	var center := Vector3.ZERO
	for p in cart.parts:
		if p.attached:
			total += p.def.mass
			center += p.at * p.def.mass
	center /= total
	cart.mass = total
	cart.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	cart.center_of_mass = center
	cart.inertia = _turning_weight(cart, center)


## How hard the cart is to spin around each axis. Weight far out counts for more.
static func _turning_weight(cart: Cart, center: Vector3) -> Vector3:
	var turn := Vector3.ZERO
	for p in cart.parts:
		if p.attached:
			var r := p.at - center
			var s := _spread(p)
			turn += p.def.mass * Vector3(
				r.y * r.y + r.z * r.z + s.y + s.z,
				r.x * r.x + r.z * r.z + s.x + s.z,
				r.x * r.x + r.y * r.y + s.x + s.y)
	return turn


## How far the part's own weight is spread along each of the cart's axes, squared.
static func _spread(p: CartPart) -> Vector3:
	var turned := Basis.from_euler(p.tilt)
	var spread := Vector3.ZERO
	for axis in 3:
		spread += turned[axis] * turned[axis] * p.def.size[axis] * p.def.size[axis] / 12.0
	return spread
