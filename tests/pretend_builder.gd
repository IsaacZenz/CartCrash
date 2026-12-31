class_name PretendBuilder
extends PretendPlayer
## A pretend player in the workshop.


func _shop() -> Workshop:
	return _game.build.workshop


func _hands() -> Hands:
	return _shop()._hands


func _plan() -> Array[PlannedPart]:
	return _shop().plan


## Stands somewhere and looks at a spot on the cart, measured from the middle of the deck.
func _look(from: Vector3, at: Vector3) -> void:
	_shop()._builder.position = from
	_shop()._builder.velocity = Vector3.ZERO
	_shop()._builder.reset_physics_interpolation()
	await _wait(2)
	var camera := _shop()._builder.camera
	camera.look_at(_shop().cart.to_global(at))
	await _wait(3)
