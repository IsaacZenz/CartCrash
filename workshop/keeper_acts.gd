class_name KeeperActs
## What shopkeepers do when someone buys or sells something. Each act says how pieces of the body
## are turned, in radians, the way WalkPose does. An arm at 0 hangs down and one at PI points up. "rise" is
## in metres and "turn" is the whole body. `t` goes from 0 to 1.

const TIME := 1.7


static func at(act: String, t: float) -> Dictionary:
	match act:
		"cheer":
			return _cheer(t)
		"stash":
			return _stash(t)
		"spin":
			return _spin(t)
		"weigh":
			return _weigh(t)
	return {}


## Both fists in the air, hopping.
static func _cheer(t: float) -> Dictionary:
	var hop := absf(sin(t * TAU * 1.5))
	return {
		arm_l = 2.2 + 0.5 * hop, hand_l = 1.5, arm_r = 2.2 + 0.5 * hop, hand_r = 1.5,
		head = 0.25, chest = 0.08, rise = 0.16 * hop,
	}


## Takes it over the counter and puts it away underneath.
static func _stash(t: float) -> Dictionary:
	var duck := smoothstep(0.35, 0.5, t) - smoothstep(0.66, 0.8, t)
	return {
		arm_l = lerpf(1.25, 0.5, duck), hand_l = lerpf(0.15, -0.9, duck),
		arm_r = lerpf(1.25, 0.5, duck), hand_r = lerpf(0.15, -0.9, duck),
		head = lerpf(-0.3, -0.7, duck), chest = lerpf(-0.2, -0.75, duck), rise = -0.35 * duck,
	}


## Once around, with one fist up.
static func _spin(t: float) -> Dictionary:
	return {
		arm_r = 2.75, hand_r = 1.5, arm_l = 0.5, hand_l = 0.9, head = 0.2,
		turn = TAU * smoothstep(0.12, 0.72, t), rise = 0.12 * sin(PI * clampf(t / 0.8, 0.0, 1.0)),
	}


## Feels how heavy it is in one hand, and nods.
static func _weigh(t: float) -> Dictionary:
	var bounce := sin(t * TAU * 2.5)
	return {
		arm_r = 0.75 + 0.22 * bounce, hand_r = 0.45 + 0.22 * bounce, arm_l = -0.35, hand_l = 0.35,
		head = -0.25 + 0.3 * sin(t * TAU * 2.0), chest = -0.08,
	}
