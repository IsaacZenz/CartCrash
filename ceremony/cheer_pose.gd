class_name CheerPose
extends WalkPose
## Standing and celebrating, each in their own way. An arm at 0 hangs down and one at PI points up.

enum Way { JUMP, PUMP, WAVE, SWAY, CLAP }

const SPEED := {Way.JUMP: 8.0, Way.PUMP: 9.0, Way.WAVE: 6.5, Way.SWAY: 3.2, Way.CLAP: 7.0}
const HOP := 0.28

var way := Way.JUMP
## How far along they are, in radians.
var beat := 0.0


func go_on(delta: float) -> void:
	beat += delta * SPEED[way]


## How far off the ground they are, in metres.
func rise() -> float:
	match way:
		Way.JUMP:
			return HOP * absf(sin(beat * 0.5))
		Way.PUMP:
			return 0.05 * absf(sin(beat))
	return 0.0


## Which way they turn, in radians.
func turn() -> float:
	return 0.3 * sin(beat * 0.5) if way == Way.SWAY else 0.12 * sin(beat * 0.3)


func _walk(legs: int) -> void:
	super(legs)
	var up := sin(beat)
	_turns.head = 0.15 + 0.1 * up
	match way:
		Way.JUMP:
			for side: String in ["l", "r"]:
				_set_arm(side, 2.7 + 0.25 * up, 1.3 + 0.2 * up)
		Way.PUMP:
			_set_arm("r", 2.45 + 0.45 * up, 1.2 + 0.4 * up)
			_set_arm("l", 0.5, 0.7)
		Way.WAVE:
			_set_arm("r", 2.7 + 0.15 * up, 1.35 + 0.5 * up)
			_set_arm("l", 2.3 - 0.35 * up, 1.1 - 0.3 * up)
		Way.SWAY:
			for side: String in ["l", "r"]:
				_set_arm(side, 2.85, 1.45)
			_turns.chest = 0.12 * up
		Way.CLAP:
			for side: String in ["l", "r"]:
				_set_arm(side, 1.0, 1.25 + 0.2 * up)
			_turns.head = -0.2
