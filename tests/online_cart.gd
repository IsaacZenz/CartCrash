class_name OnlineCart
## Puts things on the host's cart that OnlineTest wants to see happen on both computers: two for the
## friend to fire, a saw, a platform for the friend, and junk that does something.

const PLATFORM := "wooden_swivel"
## Where each goes, and which piece of the deck holds it.
const PARTS := {
	"chicken_cage": [JunkTest.CAGE, 0],
	"garden_gnome": [JunkTest.FRONT, 0],
	"digger_scoop": [Vector3(0, 0.02, -2.05), 1],
	"saw_blade": [Vector3(0, 0.6, -2.7), 1],
}


## `runs` is how many were played so far. Some carts are too heavy for all this without a better base.
static func add_gadgets(workshop: Workshop, runs: int) -> void:
	if PlanTree.find_type(workshop.plan, "passenger") < 0:
		return
	_add(workshop, "banana_base", Vector3.ZERO, 0)
	_add(workshop, "control_panel", Vector3.ZERO, workshop.plan[PlanTree.find_type(workshop.plan, "passenger")].parent)
	_add(workshop, "fireworks", BoosterTest.REAR + Vector3.UP * 0.3 * runs, 0)
	if PlanTree.find_type(workshop.plan, PLATFORM) < 0:
		_add(workshop, PLATFORM, Vector3(0, 1.4, 1.2), 2)
		_add(workshop, "stool", Vector3(0, 1.7, 1.2), PlanTree.find_type(workshop.plan, PLATFORM))
	for type: String in PARTS:
		if PlanTree.find_type(workshop.plan, type) < 0:
			_add(workshop, type, PARTS[type][0], PARTS[type][1])


static func _add(workshop: Workshop, type: String, at: Vector3, onto: int) -> void:
	workshop.edit_wanted.emit(["add", type, at, Vector3.ZERO, workshop.plan[onto].id])
