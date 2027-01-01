class_name CartJoins
## Answers questions about what is attached to what.

var _cart: Cart


func _init(cart: Cart) -> void:
	_cart = cart


## The part and everything that hangs from it.
func hanging_from(index: int) -> Array[int]:
	var found: Array[int] = [index]
	for i in _cart.parts.size():
		if _cart.parts[i].attached and _cart.parts[i].parent == index:
			found.append_array(hanging_from(i))
	return found


func weight_hanging_from(index: int) -> float:
	var weight := 0.0
	for i in hanging_from(index):
		weight += _cart.parts[i].def.mass
	return weight


## The most force a part can pass into the cart before some join on the way snaps.
func holding_strength(index: int) -> float:
	if not _cart.parts[index].attached:
		return 0.0
	var least := INF
	while _cart.parts[index].parent >= 0:
		least = minf(least, _cart.parts[index].strength)
		index = _cart.parts[index].parent
	return least


## The part closest to a spot in the world. People don't count.
func nearest_part(at: Vector3) -> int:
	var nearest := 0
	var least := INF
	for i in _cart.parts.size():
		var part := _cart.parts[i]
		var gap := _cart.to_global(part.at).distance_to(at)
		if part.attached and not part.is_rider() and gap < least:
			least = gap
			nearest = i
	return nearest


## Turns the shape number that physics reports into a part, or -1.
func part_of_shape(shape_index: int) -> int:
	var node := _cart.shape_owner_get_owner(_cart.shape_find_owner(shape_index))
	for i in _cart.parts.size():
		if _cart.parts[i].shape == node:
			return i
	return -1
