class_name Aim
## What the middle of the screen points at on the cart.

## Index of the part, or -1 for nothing.
var part := -1
## Where, and which way the surface faces, measured from the middle of the deck.
var at := Vector3.ZERO
var normal := Vector3.UP


func clear() -> void:
	part = -1


func point(camera: Camera3D, cart: Cart, reach: float) -> void:
	clear()
	var from := camera.global_position
	var to := from - camera.global_basis.z * reach
	var query := PhysicsRayQueryParameters3D.create(from, to, Layers.CARTS)
	var hit := camera.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or hit.collider != cart or hit.normal.is_zero_approx():
		return
	part = cart.joins.part_of_shape(hit.shape)
	at = cart.to_local(hit.position)
	normal = (cart.global_basis.inverse() * hit.normal).normalized()
