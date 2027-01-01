class_name LevelCarts
## Builds the rival's cart for a level, on the base that people there use.

## How firmly a boss's Little Guy sits, against 1 for yours.
const BOSS_HOLD := 0.75
## A cart heavier than this, in kilograms without its crew, hardly feels a crash. So its Little Guy sits
## that much looser, or nobody could beat it with a good bump.
const USUAL_WEIGHT := 300.0
const LOOSEST := 0.4
## What the computer warns about when a boss comes.
const BOSS_TRICK := "boss"
## Asks for a starter cart instead of one from CartBook.
const PLAIN := "none"


## Returns {name, plan, trick}. `title` is from CartBook, and `trick` is the picture in DangerIcon that
## warns about it, or "".
static func make(rng: RandomNumberGenerator, crew: int, level: Level, title: String) -> Dictionary:
	if title == PLAIN:
		var plain := RivalCarts.make(rng, crew, level.number)
		_put_on(plain.plan, level.place.rival_base)
		return plain.merged({trick = ""})
	var is_boss := title == CartBook.BOSS
	var cart := CartBook.find(title, level)
	var plan := CartKit.build(cart, rng)
	_put_on(plan, level.place.boss_base if is_boss else level.place.rival_base)
	var hold: float = cart.get("hold", BOSS_HOLD if is_boss else RivalCarts.LITTLE_GUY_HOLD)
	hold *= clampf(USUAL_WEIGHT / CartCheck.of(plan).weight, LOOSEST, 1.0)
	RivalCarts.man(plan, crew, level.number, hold, cart.get("seat", ""))
	if SturdySeat.is_needed(plan):
		SturdySeat.give(plan)
	if rng.randi() % 2:
		CartKit.mirror(plan)
	return {name = level.place.boss if is_boss else title, plan = plan, trick = cart.get("trick", BOSS_TRICK)}


static func _put_on(plan: Array[PlannedPart], base: String) -> void:
	if plan[0].type != base:
		CartBase.change(plan, base)
