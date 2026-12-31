class_name MountTest
extends PretendBuilder
## Checks where saws, wheel spikes and the scoop go, by the rules and with a pretend mouse.
## godot --headless --fixed-fps 60 -- --mounts


static func from_command_line(game: Node) -> MountTest:
	return MountTest.new(game) if "--mounts" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	_check_rules()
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
