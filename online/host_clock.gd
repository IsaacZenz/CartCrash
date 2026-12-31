class_name HostClock
## Guesses the host's clock from what arrives, and picks which moment to show.
##
## The friend's screen runs a little behind the host, so that late packets still arrive
## before they are needed.

## How far behind the host the picture is, in milliseconds, on top of the trip itself.
const BEHIND := 100.0
## How fast the guess gives way when the trip has become slower.
const FORGET := 0.002
## A gap bigger than this (ms) is jumped over instead of closed bit by bit.
const JUMP := 400.0

var _offset := 0.0
var _has_heard := false
var _shown := -INF


## The quickest packet gives the best guess, because it was held up the least.
func hear(host_time: int) -> void:
	var guess := host_time - _now()
	_offset = guess if not _has_heard else maxf(guess, lerpf(_offset, guess, FORGET))
	_has_heard = true


func start_run() -> void:
	_shown = -INF


## Moves on by `seconds` of real time and returns the host's time to show, in milliseconds.
func advance(seconds: float) -> float:
	if not _has_heard:
		return -INF
	var wanted := _now() + _offset - BEHIND
	_shown += seconds * 1000.0
	if absf(wanted - _shown) > JUMP:
		_shown = wanted
	_shown = lerpf(_shown, wanted, 1.0 - exp(-seconds * 4.0))
	return _shown


func _now() -> float:
	return Time.get_ticks_usec() / 1000.0
