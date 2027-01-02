class_name CartBreakage
## Takes a part off the cart, along with everything that hangs from it.

## Violence past this speed change (m/s) doesn't throw things any harder.
const MOST_VIOLENCE := 14.0
## How far broken parts fly. Higher is sillier.
const FLING := 0.6

var _cart: Cart


func _init(cart: Cart) -> void:
	_cart = cart


## `before` is the cart's velocity just before the hit, and `violence` how hard it was in m/s.
func break_off(index: int, before: Vector3, violence: float) -> void:
	if not _cart.parts[index].attached:
		return
	violence = minf(violence, MOST_VIOLENCE)
	var chunk := Debris.new()
	var luck := _cart.luck
	var pop := Vector3(luck.either(1), luck.randf_range(0.6, 1.6), luck.either(1)) * violence * FLING
	for i in _cart.joins.hanging_from(index):
		var p := _cart.parts[i]
		p.detach()
		if p.is_rider():
			_cart.riders.throw(p, before, violence)
		elif p.def.is_fragile:
			_cart.shattered.emit(i)
		else:
			chunk.add_part(p, _cart.global_transform)
			_cart.part_broke.emit(_cart.to_global(p.at), p.color)
	if chunk.is_empty():
		chunk.free()
	else:
		_cart.get_parent().add_child(chunk)
		chunk.release(before.lerp(_cart.linear_velocity, 0.6) + pop, luck.any_way(violence * 0.5))
		_cart.chunk_lost.emit(chunk)
	CartBalance.update(_cart)
