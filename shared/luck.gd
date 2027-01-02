class_name Luck
extends RandomNumberGenerator
## The dice of one run. Whatever changes how a run goes rolls these, so the same seed rolls the same
## again. What is only for show, such as sounds and camera shake, uses randf() and never these.
## Write `self.randf_range()` in here. Without `self` it is Godot's own function, which rolls the shared dice.


## Without a number it is different each time, for a cart that isn't in a run.
func _init(number := randi()) -> void:
	seed = number


## Up to this much to either side.
func either(most: float) -> float:
	return self.randf_range(-most, most)


## Up to this much along each axis.
func any_way(most: float) -> Vector3:
	return Vector3(either(most), either(most), either(most))


func pick(from: Array) -> Variant:
	return from[self.randi() % from.size()]
