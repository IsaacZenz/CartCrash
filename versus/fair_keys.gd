class_name FairKeys
extends Node
## On foot in a versus match, the host's keys count a moment later. A friend's keys have to travel first, and
## they see everything a moment late too, so without this the host would win most fist fights.

## Never longer than this, in milliseconds, or walking feels like wading.
const MOST := 220.0

## The host's input as the run gets it.
var late := FootInput.new()

var _real: FootInput
## How long to hold things back, in milliseconds.
var _delay: float
## Each is [when, what FootInput.pack() gave].
var _queue: Array = []


func _init(real: FootInput, trip: float) -> void:
	_real = real
	_delay = minf(HostClock.BEHIND + trip, MOST)
	late.unpack(real.pack())


func _physics_process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	_queue.append([now, _real.pack()])
	while _queue and _queue[0][0] <= now - _delay:
		late.unpack(_queue.pop_front()[1])
