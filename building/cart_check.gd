class_name CartCheck
extends RefCounted
## Looks a plan over before it rides: what it weighs, where it balances, and what will
## probably go wrong. It only warns. Riding a bad cart is allowed.

## Speed change (m/s) of an ordinary crash, for judging which joins are overloaded.
const USUAL_STOP := 5.0
const OVERLOADED := 0.95
## Wheels within this height of the lowest one are taken to touch the ground, in metres.
const LEVEL := 0.12
## The balance point should be at least this far inside the wheels, in metres.
const MARGIN := 0.12
## A balance point higher than this share of the wheels' width tips over easily.
const TIPPY := 0.95

var weight := 0.0
## What is on the base, and the most it can hold.
var carried := 0.0
var limit := 0.0
var balance := Vector3.ZERO
## Height of the lowest point of the cart, below the middle of the deck.
var lowest := 0.0
var wheels_down := 0
## How much say the driver has, from the steering wheel and the wheels in front. 1 is a lot.
var steering := 0.0
## It will fall over by itself.
var is_unbalanced := false
var warnings: Array[String] = []
## Indexes of parts whose join carries too much.
var overloaded: Array[int] = []


static func of(plan: Array[PlannedPart]) -> CartCheck:
	var check := CartCheck.new()
	check._weigh(plan)
	check._check_wheels(plan)
	check._check_joins(plan)
	check._check_steering(plan)
	check._check_triggers(plan)
	return check


## How far a part reaches below its middle.
static func hang(part: PlannedPart) -> float:
	var basis := Basis.from_euler(part.tilt)
	var half := part.def().size / 2.0
	if part.def().role == PartDef.Role.WHEEL:
		return half.y * sqrt(1.0 - basis.x.y * basis.x.y) + half.x * absf(basis.x.y)
	return absf(basis.x.y) * half.x + absf(basis.y.y) * half.y + absf(basis.z.y) * half.z


func _weigh(plan: Array[PlannedPart]) -> void:
	for part in plan:
		weight += part.def().mass
		balance += part.at * part.def().mass
		lowest = minf(lowest, part.at.y - hang(part))
	balance /= weight
	carried = WeightLimit.load_of(plan)
	limit = WeightLimit.limit_of(plan)
	if carried > limit + WeightLimit.ROUNDING:
		warnings.append("More than its base can hold. You can ride, but not add anything")


func _check_wheels(plan: Array[PlannedPart]) -> void:
	var wheels := plan.filter(_can_roll)
	if wheels.is_empty():
		is_unbalanced = true
		warnings.append("No wheels to roll on")
		return
	var floor_at := INF
	for wheel: PlannedPart in wheels:
		floor_at = minf(floor_at, wheel.at.y - hang(wheel))
	if lowest < floor_at - 0.02:
		warnings.append("Something hangs lower than the wheels and will drag")
	var area := Rect2()
	for wheel: PlannedPart in wheels:
		if wheel.at.y - hang(wheel) < floor_at + LEVEL:
			var spot := Vector2(wheel.at.x, wheel.at.z)
			area = Rect2(spot, Vector2.ZERO) if wheels_down == 0 else area.expand(spot)
			wheels_down += 1
	_check_balance(area, balance.y - floor_at)


func _check_balance(area: Rect2, height: float) -> void:
	is_unbalanced = true
	if balance.z < area.position.y + MARGIN:
		warnings.append("Front-heavy: it will dig its nose in. Add a wheel in front, or weight at the back")
	elif balance.z > area.end.y - MARGIN:
		warnings.append("Back-heavy: it will tip over backwards. Add a wheel behind, or weight in front")
	elif balance.x < area.position.x + MARGIN or balance.x > area.end.x - MARGIN:
		warnings.append("Lopsided: it will fall over sideways")
	elif height > area.size.x * TIPPY:
		warnings.append("Top-heavy: it will tip easily")
	else:
		is_unbalanced = false


## The same sum that CartDamage does for parts that weren't hit.
func _check_joins(plan: Array[PlannedPart]) -> void:
	for i in range(Blueprint.DECK_PIECES, plan.size()):
		var hanging := 0.0
		for j in PlanTree.hanging_from(plan, i):
			hanging += plan[j].def().mass
		if hanging * USUAL_STOP > plan[i].def().strength * plan[i].hold * OVERLOADED:
			overloaded.append(i)
	if overloaded:
		warnings.append("A red part carries more than its join can hold")


func _check_steering(plan: Array[PlannedPart]) -> void:
	var total := 0.0
	var turning := 0.0
	for wheel: PlannedPart in plan.filter(_can_roll):
		var share := CartWheels.share_of_steering(balance.z, wheel.at.z)
		total += share
		turning += share * wheel.def().turning
	var wheel := DriverSeat.find_wheel(plan)
	if wheel >= 0 and total > 0.0:
		steering = plan[wheel].def().steering * turning / total


func _check_triggers(plan: Array[PlannedPart]) -> void:
	if Triggers.count(plan) and ControlSeat.find(plan) < 0:
		warnings.append("Nothing can fire without a control panel. It's free at the shop, and goes on a seat")


## A wheel lying flat doesn't roll.
func _can_roll(part: PlannedPart) -> bool:
	return part.def().role == PartDef.Role.WHEEL and absf(Basis.from_euler(part.tilt).x.y) < CartWheels.FLAT
