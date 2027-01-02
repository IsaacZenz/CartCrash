class_name Purse
extends Node3D
## Your team's cash, which the Little Guy looks after. When a crash throws him off, part of it falls
## out as wads that anyone can grab. What nobody brings to your bin is gone.
## The host decides, and a friend's computer repeats it through Replay.

## `amount` is all the cash that fell out.
signal spilled(at: Vector3, amount: int, wads: Array[LooseScrap])

## The part of your cash that falls out. 0 turns this off, and 1 loses everything.
const SHARE := 0.25
## About how much is in a wad. There are never more than MOST_WADS, so they get fatter instead.
const WAD := 10
const MOST_WADS := 8
const VIOLENCE := 7.0

## Off when another computer decides.
var decides := true
## How much fell out in this run.
var lost := 0

var _run: CrashRun


func _init(run: CrashRun) -> void:
	_run = run
	run.blue.rider_lost.connect(_on_rider_lost)


## What is lost when he comes off, for a team with this much cash.
static func at_stake(cash: int) -> int:
	return floori(cash * SHARE)


func spill(at: Vector3) -> void:
	lost = _run.setup.at_stake
	var count := clampi(roundi(lost / float(WAD)), 1, MOST_WADS)
	var wads: Array[LooseScrap] = []
	for i in count:
		# Whatever doesn't divide evenly goes to the first ones.
		var wad := LooseScrap.new(ScrapLooks.cash(), lost / count + int(i < lost % count))
		_run.add_child(wad)
		wad.fling(at, _run.blue.linear_velocity, VIOLENCE, _run.luck)
		wads.append(wad)
	spilled.emit(at, lost, wads)


## Falling off before the crash costs nothing, because then there may be no time to grab it back.
func _on_rider_lost(_cart: Cart, is_little_guy: bool, ragdoll: Ragdoll) -> void:
	if decides and is_little_guy and _run.phase == CrashRun.Phase.CRASH and _run.setup.at_stake > 0:
		spill(ragdoll.torso.global_position)
