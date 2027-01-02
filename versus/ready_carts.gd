class_name ReadyCarts
## The carts to choose from in a versus duel, as long as nobody builds their own. All of them steer the
## same.

const NAMES: Array[String] = ["Battering Ram", "Brick", "Lancer", "Rocket"]
## What each is made from, see StarterCarts.
const FRAMES := {"Battering Ram": "Soapbox", "Brick": "Brick", "Lancer": "Lancer", "Rocket": "Soapbox"}
## Goes where you point it. With a race wheel, a key that is held too long spins the cart around.
const STEERING := "ship_wheel"
const BOOSTER := "fireworks"
## Where that goes: on the back of the deck.
const REAR := Vector3(0, 0.26, 1.85)


static func plan(title: String) -> Array[PlannedPart]:
	var parts := StarterCarts.plan(FRAMES[title])
	parts[DriverSeat.find_wheel(parts)].type = STEERING
	return _add_booster(parts) if title == "Rocket" else parts


## With a control panel next to the driver, who fires it.
static func _add_booster(parts: Array[PlannedPart]) -> Array[PlannedPart]:
	var blueprint := Blueprint.new(parts)
	var seat := blueprint.plan[PlanTree.find_type(blueprint.plan, Crew.DRIVER)].parent
	blueprint.apply(["add", ControlSeat.TYPE, Vector3.ZERO, Vector3.ZERO, blueprint.plan[seat].id])
	blueprint.apply(["add", BOOSTER, REAR, Vector3.ZERO, blueprint.plan[StarterCarts.BACK_DECK].id])
	return blueprint.plan
