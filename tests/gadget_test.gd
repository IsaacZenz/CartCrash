class_name GadgetTest
extends PretendBuilder
## Checks saws, wheel spikes and the scoop: where they go, that they turn, and what they do to
## another cart.
## godot --headless --fixed-fps 60 -- --gadgets

const FRONT_LEFT := 3
const FRONT_DECK := 1
## The front edge of the deck.
const NOSE := Vector3(0, 0.02, -1.65)
## How far below that something may hang.
const CLEAR := 0.38
const SAWS: Array[String] = ["saw_blade", "big_saw"]


## Only there while taking pictures.
var _camera: Camera3D


static func from_command_line(game: Node) -> GadgetTest:
	return GadgetTest.new(game) if "--gadgets" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	seed(1)
	await _wait(5)
	_check_rules()
	await _check_turning()
	await _check_sawing()
	await _check_scoop()
	await _check_workshop()
	_finish("GADGETS")


## The plan with this part on the front, and a panel for the driver if it has to be fired.
static func add_front(from: Array[PlannedPart], kind: String) -> Array[PlannedPart]:
	var blueprint := Blueprint.new(from)
	var plan := blueprint.plan
	var def := PartLibrary.find(kind)
	if def.trigger:
		var seat := plan[PlanTree.find_type(plan, "driver")].parent
		blueprint.apply(["add", ControlSeat.TYPE, Vector3.ZERO, Vector3.ZERO, plan[seat].id])
	if def.only_on_wheels:
		for i in plan.size():
			if plan[i].def().role == PartDef.Role.WHEEL:
				var place := WheelMount.mount(plan[i], def)
				blueprint.apply(["add", kind, place.origin, place.basis.get_euler(), plan[i].id])
		return plan
	# Big ones sit higher, or they would drag along the road.
	var ahead := Vector3(0, maxf(def.size.y / 2.0 - CLEAR, 0.0), -def.size.z / 2.0)
	blueprint.apply(["add", kind, NOSE + ahead, Vector3.ZERO, plan[FRONT_DECK].id])
	return plan


func _check_rules() -> void:
	var blueprint := Blueprint.new(StarterCarts.plan("Box"))
	var plan := blueprint.plan
	var spikes := ["add", "wheel_spikes", Vector3(0, 1, 0), Vector3.ZERO, plan[0].id]
	_expect(not blueprint.apply(spikes), "wheel spikes don't go on the floor")
	plan = add_front(plan, "wheel_spikes")
	var count := plan.filter(func(part: PlannedPart) -> bool: return part.type == "wheel_spikes").size()
	_expect(count == 4, "but on all four wheels")
	for part in plan:
		if part.type == "wheel_spikes":
			var wheel := plan[part.parent]
			_expect(absf(part.at.x) > absf(wheel.at.x) + 0.1, "on the outside")
			_expect((-part.place().basis.z).x * wheel.at.x > 0.0, "and pointing away from the cart")
	blueprint = Blueprint.new(plan)
	var id := blueprint.plan[-1].id
	_expect(not blueprint.apply(["move", id, Vector3.UP, Vector3.ZERO, blueprint.plan[0].id]), "they can't move off a wheel")
	_expect(blueprint.apply(["remove", id]), "but they come off")
	_expect(WheelMount.wheel_of(plan, plan.size() - 1) == plan[-1].parent, "pointing at spikes means their wheel")


## What is on a wheel goes around with it, and a saw turns by itself.
func _check_turning() -> void:
	var plan := add_front(add_front(StarterCarts.plan("Box"), "wheel_spikes"), "saw_blade")
	plan.append_array(PlannedPart.from_rows([
		["spike", Vector3(-1.2, 0.05, -1.2), FRONT_LEFT, Vector3(0, PI / 2.0, 0)],
		["plank", Vector3(1.2, 0.05, -1.2), FRONT_LEFT + 1]]))
	var cart := _put(plan, Vector3(0, 0, CrashRun.START_Z - 20.0), 0.0)
	var spike := cart.parts[-2]
	var before := spike.visual.position - cart.parts[FRONT_LEFT].visual.position
	cart.launch(CrashRun.START_SPEED)
	var furthest := 0.0
	var saw := _saw_of(cart)
	var angle := saw.basis
	var most_slip := 0.0
	for i in 40:
		await _wait(1)
		var wheel := cart.parts[FRONT_LEFT].visual
		var arm := spike.visual.position - wheel.position
		furthest = maxf(furthest, arm.distance_to(before))
		most_slip = maxf(most_slip, absf(arm.length() - before.length()))
	_expect(furthest > 0.25, "an ordinary spike goes around with its wheel: %.2f m" % furthest)
	_expect(most_slip < 0.01, "and stays stuck to it")
	_expect(cart.parts[-1].visual.position.is_equal_approx(cart.parts[-1].at), "a plank on a wheel stays put")
	_expect(not saw.basis.is_equal_approx(angle), "the saw spins")
	cart.free()


## A cart leans against another one for a second, slower than what counts as a hit.
func _check_sawing() -> void:
	var worn := {}
	for kind: String in ["log_ram", "saw_blade", "big_saw"]:
		var target := _put(StarterCarts.plan("Soapbox"), Vector3(0, 0, -2.6), PI)
		var reach := PartLibrary.find(kind).size.z
		var cart := _put(add_front(StarterCarts.plan("Box"), kind), Vector3(0, 0, 1.65 + reach + 0.5), 0.0)
		_watch(Vector3(4.5, 2.2, 0.5))
		var sparks := [0]
		target.sawed.connect(func(_at: Vector3) -> void: sparks[0] += 1)
		for i in 60:
			cart.apply_central_force(Vector3(0, 0, -600))
			await _wait(1)
		var health := 0.0
		for part in target.parts:
			health += part.health if part.attached and not part.is_rider() else 0.0
		worn[kind] = target.parts.size() - 2 - health
		_expect((sparks[0] > 0) == (kind in SAWS), "%s: %d showers of sparks" % [kind, sparks[0]])
		_expect(target.has_little_guy() and target.has_driver(), "nobody is sawn off")
		await _shoot("leaning_" + kind)
		target.free()
		cart.free()
	print("worn: ", worn)
	_expect(worn.saw_blade > worn.log_ram + 0.2, "a saw cuts what it leans against")
	_expect(worn.big_saw > worn.saw_blade, "and a big one cuts more")


func _check_scoop() -> void:
	var tipped := {}
	for is_fired: bool in [false, true]:
		var plan := add_front(StarterCarts.plan("Box"), "digger_scoop")
		var target := _put(StarterCarts.plan("Soapbox"), Vector3(0, 0, -3.2), PI)
		var cart := _put(plan, Vector3(0, 0, 2.6), 0.0)
		await _wait(20)
		_watch(Vector3(6.5, 2.0, 0))
		cart.fired.connect(_game._effects._on_fired)
		var arms: Node3D = cart.parts[PlanTree.find_type(plan, "digger_scoop")].visual.get_node("Arms")
		var highest := 0.0
		if is_fired:
			_expect(cart.triggers.pull(1) and not cart.triggers.pull(1), "the scoop fires once")
		tipped[is_fired] = 1.0
		var ours := 1.0
		for i in 90:
			await _wait(1)
			tipped[is_fired] = minf(tipped[is_fired], target.global_basis.y.y)
			ours = minf(ours, cart.global_basis.y.y)
			highest = maxf(highest, arms.rotation.x)
			if is_fired and i in [6, 20, 40]:
				await _shoot("scoop_%d" % i)
		print("scoop fired %s: they tip to %.2f, we tip to %.2f" % [is_fired, tipped[is_fired], ours])
		_expect((highest > 1.0) == is_fired, "the bucket swings up only when fired")
		_expect(ours > 0.8, "we stay on our wheels")
		_expect(not is_fired or cart.triggers.state(cart.triggers.all()[0]) == CartTriggers.State.USED, "then it is used up")
		target.free()
		cart.free()
	_expect(tipped[true] < tipped[false] - 0.2, "the scoop tips them over")


func _check_workshop() -> void:
	if _camera:
		_camera.free()
	RichShop.fill(_game.duel.shop)
	_game.duel.player_plan = StarterCarts.plan("Box")
	_game.open_build()
	await _wait(160 if _shots else 10)
	RenderingServer.render_loop_enabled = false
	var panel := _shop()._panel
	for family: PartDef.Family in [PartDef.Family.WEAPONS, PartDef.Family.BOOSTERS]:
		panel.open()
		panel._tabs.open(panel._branches[ShopPanel.FAMILIES.keys().find(family)])
		await _wait(4)
		await _shoot("shop_%d" % family)
		panel.close()
	_shop()._on_part_picked("wheel_spikes")
	await _look(Vector3(-3.2, 0, -1.2), Vector3(-0.3, 0.05, 0.1))
	_expect("wheel" in _hands().problem, "pointing at the floor says it needs a wheel: " + _hands().problem)
	await _look(Vector3(-3.2, 0, -1.2), Vector3(-0.95, -0.12, -1.2))
	_expect(_hands().problem == "", "a wheel will do: " + _hands().problem)
	await _click(MOUSE_BUTTON_LEFT)
	_expect(PlanTree.find_type(_plan(), "wheel_spikes") >= 0, "a click puts them there")
	await _look(Vector3(-3.2, 0, -1.2), Vector3(-0.95, -0.12, -1.2))
	_expect(_hands().problem != "", "one set fits on a wheel: " + _hands().problem)
	_hands().put_back()
	for kind: String in ["saw_blade", "digger_scoop"]:
		_shop()._on_part_picked(kind)
		await _look(Vector3(-0.6, 0, -4.2), Vector3(0, 0.0, -1.66))
		_expect(_hands().problem == "", "%s fits on the front: %s" % [kind, _hands().problem])
		await _shoot("holding_" + kind)
		_hands().put_back()
	_shop()._on_part_picked("saw_blade")
	await _look(Vector3(-3.4, 0, 0), Vector3(-0.8, 0.0, 0))
	await _click(MOUSE_BUTTON_LEFT)
	_expect(PlanTree.find_type(_plan(), "saw_blade") >= 0, "a saw goes on the side")
	_hands().put_back()
	await _look(Vector3(-3.0, 0, -3.4), Vector3(-0.8, 0, -0.6))
	await _shoot("on_the_side")


func _saw_of(cart: Cart) -> Spinner:
	for part in cart.parts:
		if part.type in SAWS:
			return part.visual.find_children("*", "Node3D", true, false).filter(
				func(node: Node) -> bool: return node is Spinner)[0]
	return null


## Looks at the middle of the valley from here, for pictures.
func _watch(from: Vector3) -> void:
	if not _shots:
		return
	if not _camera:
		_camera = Camera3D.new()
		_game.add_child(_camera)
	var road := Vector3(0, Hill.height(0, 0), 0)
	_camera.look_at_from_position(road + from, road + Vector3(0, 0.7, -0.5))
	_camera.make_current()


## On the road, `at` metres from the middle of the valley.
func _put(plan: Array[PlannedPart], at: Vector3, facing: float) -> Cart:
	var cart := Cart.new(plan, "blue" if facing == 0.0 else "red", CrashRun.PLAYER_TRIM)
	cart.position = Vector3(at.x, Hill.height(at.x, at.z) + CrashRun.DROP - CartCheck.of(plan).lowest, at.z)
	cart.basis = Basis(Vector3.RIGHT, Hill.slope(at.x, at.z)) * Basis(Vector3.UP, facing)
	_game.add_child(cart)
	return cart
