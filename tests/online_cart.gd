class_name OnlineCart
## Puts things on the host's cart that OnlineTest wants to see happen on both computers: two for the
## friend to fire, a saw, a wooden arm, a platform for the friend, and junk that does something.

const PLATFORM_AT := Vector3(0, 1.4, 1.2)
## By cart: the platform for the friend, and the big weapon on it with its place from there.
const GUNS := {
	"Soapbox": ["iron_swivel", "harpoon_gun", Vector3(0, 0.33, -0.65)],
	"Brick": ["steel_swivel", "pirate_cannon", Vector3(0, 0.33, -0.9)],
	"Lancer": ["steel_swivel", "ball_crane", Vector3(0, 1.01, -0.45)],
}
## Where each goes, and which piece of the deck holds it.
const PARTS := {
	"chicken_cage": [JunkTest.CAGE, 0],
	"garden_gnome": [JunkTest.FRONT, 0],
	"digger_scoop": [Vector3(0, 0.02, -2.05), 1],
	"wooden_arm": [Vector3(0.5, 0.51, -1.1), 1],
	"saw_blade": [Vector3(0, 0.6, -2.7), 1],
}


## `runs` is how many were played so far. Some carts are too heavy for all this without a better base.
static func add_gadgets(workshop: Workshop, runs: int, cart_name: String) -> void:
	if PlanTree.find_type(workshop.plan, "passenger") < 0:
		return
	_add(workshop, "banana_base", Vector3.ZERO, 0)
	_add(workshop, "control_panel", Vector3.ZERO, workshop.plan[PlanTree.find_type(workshop.plan, "passenger")].parent)
	_add(workshop, "fireworks", BoosterTest.REAR + Vector3.UP * 0.3 * runs, 0)
	var gun: Array = GUNS[cart_name]
	if PlanTree.find_type(workshop.plan, gun[0]) < 0:
		_add(workshop, gun[0], PLATFORM_AT, 2)
		_add(workshop, "stool", PLATFORM_AT + Vector3.UP * 0.3, PlanTree.find_type(workshop.plan, gun[0]))
	if PlanTree.find_type(workshop.plan, gun[1]) < 0:
		_add(workshop, gun[1], PLATFORM_AT + gun[2], PlanTree.find_type(workshop.plan, gun[0]))
	for type: String in PARTS:
		if PlanTree.find_type(workshop.plan, type) < 0:
			_add(workshop, type, PARTS[type][0], PARTS[type][1])


## A careless part can tip the cart over at the start. Then no friend is left on it to fire anything.
static func watch_for_tipping(run: CrashRun, after: float) -> void:
	run.started.connect(func() -> void:
		await run.get_tree().create_timer(after).timeout
		if not run.player.parts.any(func(p: CartPart) -> bool: return p.attached and Crew.is_passenger(p.type)):
			print("TIPPED"))


## Says whether the wooden arm went off. Both computers have to agree.
static func print_arm(cart: Cart) -> void:
	for part in cart.parts:
		if part.type == ArmTest.KIND:
			print("ARM %s" % ["down" if cart.arms.is_used(part) else "up"])


static func _add(workshop: Workshop, type: String, at: Vector3, onto: int) -> void:
	workshop.edit_wanted.emit(["add", type, at, Vector3.ZERO, workshop.plan[onto].id])
