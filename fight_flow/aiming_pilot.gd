class_name AimingPilot
extends Pilot
## Steers straight at another cart. Used by rivals and by the automatic test.

var _target: Cart
## Shifts the aim sideways, in metres.
var _miss: float


func _init(target: Cart, miss: float) -> void:
	_target = target
	_miss = miss


func drive(cart: Cart) -> void:
	var to := cart.to_local(_target.global_position + Vector3(_miss, 0, 0))
	var is_past := to.z > -2.0
	cart.steer = 0.0 if is_past else clampf(atan2(to.x, -to.z) * 5.0, -1.0, 1.0)
