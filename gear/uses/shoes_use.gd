extends GearUse
## Running shoes. A shoe only helps on a foot you still have.

const FASTER := 0.2


func update(_delta: float) -> void:
	_me.walker.fleetness = 1.0 + FASTER * Limbs.legs(_me.walker.missing) / 2.0
