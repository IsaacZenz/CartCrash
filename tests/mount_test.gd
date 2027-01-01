class_name MountTest
extends PretendBuilder
## Checks where saws, wheel spikes, the scoop and swivel platforms go, by the rules and with a pretend mouse.
## godot --headless --fixed-fps 60 -- --mounts


static func from_command_line(game: Node) -> MountTest:
	return MountTest.new(game) if "--mounts" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	_check_rules()
	_check_hubs()
	await _check_workshop()
	_finish("MOUNTS")


func _check_rules() -> void:
	var blueprint := Blueprint.new(StarterCarts.plan("Box"))
	var plan := blueprint.plan
	var spikes := ["add", "wheel_spikes", Vector3(0, 1, 0), Vector3.ZERO, plan[0].id]
	_expect(not blueprint.apply(spikes), "wheel spikes don't go on the floor")
	plan = GadgetTest.add_front(plan, "wheel_spikes")
	var count := plan.filter(func(part: PlannedPart) -> bool: return part.type == "wheel_spikes").size()
	_expect(count == 4, "but on all four wheels")
	for part in plan:
		if part.type == "wheel_spikes":
			var wheel := plan[part.parent]
			_expect(absf(part.at.x) > absf(wheel.at.x) + 0.1, "on the outside")
			_expect((-part.place().basis.z).x * wheel.at.x > 0.0, "and pointing away from the cart")
	blueprint = Blueprint.new(plan)
	var id := blueprint.plan[-1].id
	var move := ["move", id, Vector3.UP, Vector3.ZERO, blueprint.plan[0].id]
	_expect(not blueprint.apply(move), "they can't move off a wheel")
	_expect(blueprint.apply(["remove", id]), "but they come off")
	_expect(WheelMount.wheel_of(plan, plan.size() - 1) == plan[-1].parent, "pointing at spikes means their wheel")


## Wheels touch the cart with their middle, also when they lean or the surface does.
func _check_hubs() -> void:
	var floor_piece := StarterCarts.plan("Box")[0]
	var side := Vector3(0.8, 0, 0)
	for type: String in ["little_wheel", "wood_wheel", "monster_tire"]:
		var def := PartLibrary.find(type)
		for lean: float in [0.0, 0.02, 0.06, 0.3]:
			for snapping: bool in [true, false]:
				var tilt := Vector3(0, 0, lean)
				var leaning := Placement.work_out(def, side, Vector3.RIGHT, floor_piece, tilt, snapping)
				_expect(_hub_gap(leaning, def, side) < 0.02, "a %s leaning %s joins at its hub" % [type, lean])
				var slope := Vector3.RIGHT.rotated(Vector3.BACK, lean)
				var sloped := Placement.work_out(def, side, slope, floor_piece, Vector3.ZERO, snapping)
				_expect(_hub_gap(sloped, def, side) < 0.02, "a %s on a slope of %s too" % [type, lean])
		var edge := Placement.work_out(def, Vector3(-0.7, 0.11, 0), Vector3.UP, floor_piece, Vector3.ZERO, true)
		_expect(absf(edge.origin.y) < 0.02, "pointing at the edge of the floor puts a %s beside it" % type)
		_expect(edge.origin.x < -0.8, "on the outside")
	var wood := PartLibrary.find("wood_wheel")
	var middle := Placement.work_out(wood, Vector3(0, 0.11, 0), Vector3.UP, floor_piece, Vector3.ZERO, true)
	_expect(middle.origin.y > 0.4, "in the middle of the floor a wheel stands up")


## How far the middle of a wheel's inner face is from a spot.
func _hub_gap(place: Transform3D, def: PartDef, spot: Vector3) -> float:
	return (place * Vector3(-def.size.x / 2.0, 0, 0)).distance_to(spot)


func _check_workshop() -> void:
	RichShop.fill(_game.duel.shop)
	_game.duel.player_plan = StarterCarts.plan("Box")
	_game.open_build()
	# With a screen, the parts get their pictures now. The hill would only slow that down.
	get_viewport().disable_3d = true
	await _wait(240 if _shots else 10)
	get_viewport().disable_3d = false
	RenderingServer.render_loop_enabled = false
	var panel := _shop()._panel
	for family: PartDef.Family in [PartDef.Family.WEAPONS, PartDef.Family.BOOSTERS, PartDef.Family.BASES,
			PartDef.Family.SWIVELS]:
		panel.open()
		panel._tabs.open(panel._branches[ShopPanel.FAMILIES.keys().find(family)])
		await _wait(4)
		await _shoot("shop_%d" % family)
		panel.close()
	await _check_wheel_by_mouse()
	await _check_wheel_and_front()
	await _check_platform()


func _check_wheel_by_mouse() -> void:
	_shop()._on_part_picked("monster_tire")
	var board := _plan()[PlanTree.find_type(_plan(), "low_board") + 1]
	var top := board.at + Vector3(0, board.def().size.y / 2.0, 0.6)
	await _look(Vector3(2.6, 0, board.at.z + 0.6), top)
	await _shoot("holding_tire")
	_expect(_hands().problem == "", "the biggest tire fits beside the top of a side board: " + _hands().problem)
	var hub := _hands()._target.spot.origin
	_expect(hub.x > top.x + 0.2 and hub.y < top.y, "with its middle against the board: %s" % hub)
	_hands().put_back()


func _check_wheel_and_front() -> void:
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


## Builds a jousting turret with the mouse.
func _check_platform() -> void:
	var from := Vector3(-1.6, 0, -4.0)
	_shop()._on_part_picked("wooden_swivel")
	await _look(from, Vector3(0, 0.11, -1.0))
	_expect(_hands().problem == "", "a swivel platform goes on the floor: " + _hands().problem)
	await _click(MOUSE_BUTTON_LEFT)
	_hands().put_back()
	var platform := _plan()[PlanTree.find_type(_plan(), "wooden_swivel")]
	var top := platform.at + Vector3.UP * 0.06
	_shop()._on_part_picked("stool")
	await _look(from, top)
	await _click(MOUSE_BUTTON_LEFT)
	var stool := PlanTree.find_type(_plan(), "stool")
	var off := _plan()[stool].at - platform.at
	_expect(stool >= 0 and Vector2(off.x, off.z).length() < 0.01, "a stool snaps to its middle: %s" % off)
	await _look(from, top + Vector3(-0.45, 0, 0.0))
	_expect("only one seat" in _hands().problem, "a second one doesn't fit: " + _hands().problem)
	_shop()._on_part_picked("fridge")
	await _look(from, top + Vector3(-0.45, 0, 0.0))
	_expect("platform can hold" in _hands().problem, "a fridge is too heavy: " + _hands().problem)
	await _shoot("platform_too_heavy")
	_shop()._on_part_picked("lance")
	await _look(Vector3(0, 0, -4.6), _plan()[stool].at + Vector3(0, 0, -0.2))
	_expect(_hands().problem == "", "a pole goes on the stool: " + _hands().problem)
	await _click(MOUSE_BUTTON_LEFT)
	_hands().put_back()
	var pole := PlanTree.find_type(_plan(), "lance")
	_expect(pole >= 0 and SwivelPlatform.under(_plan(), pole) >= 0, "and turns with the platform")
	await _look(Vector3(-3.2, 0, -3.4), Vector3(0, 0.4, -1.4))
	await _shoot("turret")
