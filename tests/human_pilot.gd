class_name HumanPilot
extends Pilot
## Steers a cart about as well as a person does: late, with keys that are either down or up, and not aimed
## all that well. For finding out how often two people would meet in a versus duel.

## Seconds between what they see and what they do, how far beside the other cart they may aim in metres, and
## how far off they have to be before they press a key, in radians. Nobody is home with "hands_off", and
## "masher" presses whatever.
const KINDS := {"good": [0.25, 0.4, 0.04], "beginner": [0.5, 2.0, 0.1], "hands_off": [], "masher": []}
const MASH_TIME := 0.5

var _target: Cart
var _kind: String
var _rng := RandomNumberGenerator.new()
var _miss := 0.0
## What they saw: [seconds, which way to go].
var _seen: Array = []
var _clock := 0.0
var _next_mash := 0.0


func _init(target: Cart, kind: String, number: int) -> void:
	_target = target
	_kind = kind
	_rng.seed = number
	if KINDS[kind]:
		_miss = _rng.randf_range(-1.0, 1.0) * KINDS[kind][1]


func drive(cart: Cart) -> void:
	_clock += cart.get_physics_process_delta_time()
	if _kind == "masher" and _clock > _next_mash:
		_next_mash = _clock + _rng.randf() * MASH_TIME
		cart.steer = _rng.randi_range(-1, 1)
	if not KINDS[_kind]:
		return
	_seen.append([_clock, _way_to_go(cart)])
	while _seen[0][0] < _clock - KINDS[_kind][0]:
		cart.steer = _seen.pop_front()[1]


func _way_to_go(cart: Cart) -> float:
	var to := cart.to_local(_target.global_position + Vector3(_miss, 0, 0))
	var off := atan2(to.x, -to.z)
	return signf(off) if to.z < 0.0 and absf(off) > KINDS[_kind][2] else 0.0
