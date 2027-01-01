class_name LevelCarts
## Makes a rival's cart fit the level: a better base in later places, and a special one for a boss.

## Every boss starts from the starter cart with the most metal.
const BOSS_CART := "Brick"
## How firmly a boss's Little Guy sits, against 1 for yours.
const BOSS_HOLD := 0.75
## Where the back of a boss's weapon is.
const NOSE := -1.83


## Returns {name, plan}, like RivalCarts. `trick` is from RivalTricks, and a boss doesn't need one.
static func make(rng: RandomNumberGenerator, crew: int, level: Level, trick := "") -> Dictionary:
	if PracticeCart.is_for(level) and not trick:
		return PracticeCart.make(crew)
	if not level.is_boss:
		var rival := RivalCarts.make(rng, crew, level.number, "", trick)
		_put_on(rival.plan, level.place.rival_base)
		return rival
	var boss := RivalCarts.make(rng, crew, level.number, BOSS_CART)
	_put_on(boss.plan, level.place.boss_base)
	_arm(boss.plan, level.place.boss_weapon)
	for part: PlannedPart in boss.plan:
		if part.type == "little_guy":
			part.hold = BOSS_HOLD
	boss.name = level.place.boss
	return boss


static func _put_on(plan: Array[PlannedPart], base: String) -> void:
	if plan[0].type != base:
		CartBase.change(plan, base)


static func _arm(plan: Array[PlannedPart], weapon: String) -> void:
	var size := PartLibrary.find(weapon).size
	var at := Vector3(0, maxf(size.y / 2.0 - 0.05, 0.12), NOSE - size.z / 2.0)
	plan.append_array(PlannedPart.from_rows([[weapon, at, 1]]))
