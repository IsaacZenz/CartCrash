class_name WalkPose
## Works out where every piece of a body goes when someone is on their feet: standing,
## walking, hopping, crawling, rolling, carrying and swinging. All plain sums.
##
## A positive angle lifts something that points forward. BodyPlan describes people sitting,
## so a thigh has to turn a quarter down before it hangs straight.

## What the arms are busy with: nothing, one or two small things, or something big over the
## head.
enum Hold { NOTHING, ONE_HAND, BOTH_HANDS, OVERHEAD }

const QUARTER := PI / 2.0
const STRIDE := 0.75
## How often someone without arms or legs turns over for each step, and how far their hips are from
## the middle of them, in metres.
const ROLL := 2.0
const HALF_TRUNK := 0.3
## Crouching: how far the thighs come up and the back leans, in radians.
const KNEES := 1.35
const LEAN := 0.3
const MOST_LOOK := 0.7

## How far through a step, in radians. It goes up with the distance walked.
var step := 0.0
## 0 stands still and 1 walks at full speed.
var effort := 0.0
var missing: Array[String] = []
var hold := Hold.NOTHING
## How far through a swing, from 0 to 1. Below 0 there is none.
var swing := -1.0
## Swings a held thing down from above instead of punching.
var has_club := false

## How far down they crouch, from 0 to 1, and how far up they look, in radians. Only while building.
var crouch := 0.0
var look := 0.0

var _turns := {}


## Returns {piece: Transform3D}, with the ground at height 0 and forward along -Z.
func places(plan: Dictionary) -> Dictionary:
	var legs := Limbs.legs(missing)
	_turns = {hips = 0.0, chest = -0.08 * effort - LEAN * crouch, head = clampf(look, -MOST_LOOK, MOST_LOOK)}
	if Limbs.has_none(missing):
		_lie_flat()
	elif legs == 0:
		_crawl()
	else:
		_walk(legs)
	if swing >= 0.0:
		_swing()
	var found := _chain(plan)
	if Limbs.has_none(missing):
		_roll(found)
	return _stand_on_ground(plan, found, legs)


func _walk(legs: int) -> void:
	var stride := STRIDE * effort * sin(step)
	var grip := Limbs.grips(missing)[0]
	for side: String in ["l", "r"]:
		var way := stride if side == "l" else -stride
		if legs == 1:
			# One leg bends and pushes off again.
			way = 0.35 * effort * sin(step)
		_turns["leg_" + side] = -QUARTER + way + KNEES * crouch
		_turns["foot_" + side] = way * 0.4 - maxf(-way, 0.0) * 0.9 - 0.08 - KNEES * crouch
		if hold == Hold.OVERHEAD:
			_set_arm(side, 2.7, 1.45)
		elif hold == Hold.BOTH_HANDS or (hold == Hold.ONE_HAND and "hand_" + side == grip):
			_set_arm(side, 0.25, 0.05)
		else:
			_set_arm(side, -way * 0.8, -QUARTER + 0.35 - way * 0.5)


func _crawl() -> void:
	_turns.hips = -1.35
	_turns.chest = -1.2
	_turns.head = -0.35
	for side: String in ["l", "r"]:
		_turns["leg_" + side] = -QUARTER
		_turns["foot_" + side] = 0.0
		var way := sin(step + (0.0 if side == "l" else PI))
		_set_arm(side, 1.1 + 0.6 * way * effort, 0.1)


func _lie_flat() -> void:
	_turns.chest = 0.0
	for side: String in ["l", "r"]:
		_turns["leg_" + side] = 0.0
		_turns["foot_" + side] = 0.0
		_set_arm(side, 0.0, 0.0)


## Lays them across the way they are going, and turns them over like a log.
func _roll(found: Dictionary) -> void:
	var over := Basis(Vector3.RIGHT, -step * ROLL) * Basis(Vector3.BACK, -QUARTER)
	for piece: String in found:
		var at: Vector3 = over * found[piece].origin + Vector3.LEFT * HALF_TRUNK
		found[piece] = Transform3D(over * found[piece].basis, at)


func _set_arm(side: String, upper: float, lower: float) -> void:
	_turns["arm_" + side] = upper
	_turns["hand_" + side] = lower


## Winds up slowly, comes around fast, then hangs there for a moment.
func _swing() -> void:
	var reach := smoothstep(0.35, 0.6, swing) - 0.35 * smoothstep(0.75, 1.0, swing)
	var side := "l" if "arm_r" in missing else "r"
	var twist := lerpf(-0.9, 0.8, reach) * (1.0 if side == "l" else -1.0) * -1.0
	if Limbs.arms(missing) == 0:
		# With no arms left, the head has to do.
		_turns.chest = lerpf(0.35, -1.0, reach)
		_turns.head = lerpf(0.4, -1.2, reach)
		return
	if has_club:
		_set_arm(side, lerpf(3.3, 0.7, reach), lerpf(2.2, -0.2, reach))
		_turns.chest = _turns.chest + lerpf(0.25, -0.5, reach)
		twist *= 0.4
	else:
		_set_arm(side, lerpf(-0.4, 1.35, reach), lerpf(0.4, 0.0, reach))
	_turns.twist = twist


func _chain(plan: Dictionary) -> Dictionary:
	var twist := Basis(Vector3.UP, _turns.get("twist", 0.0))
	var found := {}
	for piece: String in plan:
		var turn := Basis(Vector3.RIGHT, _turns[piece])
		if piece != "hips" and not (piece.begins_with("leg") or piece.begins_with("foot")):
			turn = twist * turn
		var at := Vector3.ZERO
		if plan[piece].has("to"):
			var onto: String = plan[piece].to
			var joint: Vector3 = found[onto] * (plan[piece].pin - plan[onto].at)
			at = joint - turn * (plan[piece].pin - plan[piece].at)
		found[piece] = Transform3D(turn, at)
	return found


func _stand_on_ground(plan: Dictionary, found: Dictionary, legs: int) -> Dictionary:
	var lowest := INF
	var gone := Limbs.pieces(missing)
	for piece: String in found:
		if piece not in gone:
			var basis: Basis = found[piece].basis
			var half: Vector3 = plan[piece].size / 2.0
			var hang := absf(basis.x.y) * half.x + absf(basis.y.y) * half.y + absf(basis.z.y) * half.z
			lowest = minf(lowest, found[piece].origin.y - hang)
	var lift := 0.22 * effort * absf(sin(step)) if legs == 1 else 0.0
	for piece: String in found:
		found[piece].origin.y += lift - lowest
	return found
