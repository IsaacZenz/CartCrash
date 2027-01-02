class_name RopeEnd
extends RefCounted
## What a harpoon is stuck in. When that part breaks off, or the person is thrown, it stays in them.

## What gets pulled: a cart, loose parts or a piece of a person.
var body: RigidBody3D
## Null once it is off its cart.
var _part: CartPart
## Where the harpoon is, from the middle of the part, or else of the body.
var _local: Transform3D


func _init(cart: Cart, part: CartPart, place: Transform3D) -> void:
	body = cart
	_part = part
	_local = PartHits.place(cart, part).affine_inverse() * place
	cart.chunk_lost.connect(_on_chunk_lost)
	cart.rider_lost.connect(_on_rider_lost)
	cart.shattered.connect(_on_shattered)


func is_there() -> bool:
	return is_instance_valid(body)


func place() -> Transform3D:
	return (PartHits.place(body, _part) if _part else body.global_transform) * _local


func pull(force: Vector3) -> void:
	var at := place().origin - body.global_position
	if body is Cart:
		at = (body.global_basis * body.center_of_mass).lerp(at, Smash.LEVER)
	body.apply_force(force, at)


## Wears down the weakest join between here and the middle of the cart, by pulling this hard for so many seconds.
func tear(load: float, seconds: float) -> void:
	if not _part:
		return
	var cart: Cart = body
	var index := cart.parts.find(_part)
	var weakest := -1
	var least := INF
	while cart.parts[index].parent >= 0:
		var part := cart.parts[index]
		var holds := CartDamage.left_in(part)
		if holds < least:
			least = holds
			weakest = index
		index = part.parent
	if weakest < 0:
		return
	var blow := Blow.new(cart, weakest, Blow.Kind.CUT, "rope", load, 3.0)
	blow.bite = seconds
	blow.spares_arms = true
	blow.at_once = true
	CartDamage.apply(blow)


func _on_chunk_lost(chunk: Debris) -> void:
	if chunk.pieces.any(func(piece: Dictionary) -> bool: return piece.part == _part):
		_move_to(chunk, chunk.global_transform.affine_inverse() * place())


func _on_rider_lost(_cart: Cart, _is_little_guy: bool, ragdoll: Ragdoll) -> void:
	if _part and ragdoll.part == _part:
		_move_to(ragdoll.torso, Transform3D(_local.basis, Vector3.ZERO))


func _on_shattered(index: int) -> void:
	if _part and body is Cart and body.parts[index] == _part:
		_part = null
		body = null


func _move_to(next: RigidBody3D, local: Transform3D) -> void:
	_local = local
	body = next
	_part = null
