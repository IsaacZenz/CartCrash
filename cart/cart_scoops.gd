class_name CartScoops
## Flings up scoops when they are fired. Whatever cart is in front of one gets thrown the way the
## scoop's top faces, and our own cart is pushed the other way.

## How far in front of the scoop's edge it still gets hold of a cart, in metres.
const REACH := 0.7
## The same for above it and below it.
const TALL := 0.35
## How much of the push our own cart feels. With all of it, a scoop would bury our own nose.
const KICK := 0.35

var _cart: Cart
## Seconds that each scoop still goes up, by part.
var _left := {}


func _init(cart: Cart) -> void:
	_cart = cart


func fling(part: CartPart) -> void:
	_left[part] = part.def.lift_time


func left(part: CartPart) -> float:
	return _left.get(part, 0.0)


func swing(delta: float) -> void:
	for part: CartPart in _left:
		_left[part] = maxf(_left[part] - delta, 0.0)


func push() -> void:
	for part: CartPart in _left:
		if not part.attached or _left[part] <= 0.0:
			continue
		var place := _cart.global_transform * Transform3D(Basis.from_euler(part.tilt), part.at)
		var edge := place * Vector3(0, 0, -part.def.size.z / 2.0)
		for other in _carts_at(place, part.def.size):
			var force := place.basis.y * part.def.lift
			other.apply_force(force, edge - other.global_position)
			_cart.apply_force(-force * KICK, edge - _cart.global_position)


## The other carts in the scoop or right in front of it.
func _carts_at(place: Transform3D, size: Vector3) -> Array[Cart]:
	var box := BoxShape3D.new()
	box.size = size + Vector3(0, TALL * 2.0, REACH)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	query.transform = place.translated_local(Vector3(0, 0, -REACH / 2.0))
	query.collision_mask = Layers.CARTS
	query.exclude = [_cart.get_rid()]
	var found: Array[Cart] = []
	for hit in _cart.get_world_3d().direct_space_state.intersect_shape(query):
		if hit.collider is Cart and hit.collider not in found:
			found.append(hit.collider)
	return found
