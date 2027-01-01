class_name WorkshopTest
extends PretendBuilder
## Builds with a pretend mouse and keyboard, and checks what came of it.
## godot --headless --fixed-fps 60 -- --workshop

static func from_command_line(game: Node) -> WorkshopTest:
	return WorkshopTest.new(game) if "--workshop" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	await _wait(5)
	RichShop.fill(_game.duel.shop)
	_game.open_build()
	# With a screen, this is also when the parts list gets its pictures.
	await _wait(80 if _shots else 10)
	RenderingServer.render_loop_enabled = false
	await _shoot("start")
	await _check_parts_list()
	await _check_keys()
	await _check_placing()
	await _check_steering()
	await _check_moving()
	await _check_warnings()
	await _check_done()
	_finish("WORKSHOP")


func _check_parts_list() -> void:
	if _shots:
		await _look(Vector3(2.7, 0, 2.2), Workshop.STAND + Vector3(0, 0.3, 0))
		await _shoot("stand")
	await _key(KEY_E)
	await _shoot("parts")
	_expect(_shop()._panel.is_open() and not _shop()._builder.has_control, "E opens the shop at the stand")
	# Once in the middle of the list, and once beside the box.
	for at: Vector2 in [get_viewport().get_visible_rect().get_center(), Vector2(5, 5)]:
		await _scroll_past_the_end(at)
		_expect(_shop()._panel.is_open() and not _shop()._builder.has_control, "scrolling at %s keeps the pointer" % at)
	await _key(KEY_ESCAPE)
	_expect(_shop()._builder.has_control, "Esc leaves the stand")
	await _look(Vector3(3.6, 0, -1.6), Vector3.ZERO)
	await _key(KEY_E)
	_expect(not _shop()._panel.is_open(), "the shop is only at the stand")


func _scroll_past_the_end(at: Vector2) -> void:
	for button: MouseButton in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
		for i in 60:
			var event := InputEventMouseButton.new()
			event.position = at
			event.global_position = at
			event.button_index = button
			event.pressed = true
			get_viewport().push_input(event)
	await _wait(2)


func _check_keys() -> void:
	await _key(KEY_SPACE)
	await _key(KEY_R)
	_expect(_game.run.phase == CrashRun.Phase.READY and _game.build.is_open(), "ride keys do nothing here")
	_shop().let_go()
	_expect(not _shop()._builder.has_control, "a box on the screen gets the mouse")
	await _wheel(1)
	_expect(not _shop()._builder.has_control, "scrolling doesn't take it back")
	await _click(MOUSE_BUTTON_LEFT)
	_expect(_shop()._builder.has_control, "a click takes it back")


func _check_placing() -> void:
	var before := _plan().size()
	_shop()._on_part_picked("tractor_tire")
	await _look(Vector3(3.2, 0, 0.6), Vector3(0.8, 0.0, 0.0))
	await _shoot("holding_wheel")
	_expect(_hands().problem == "", "a wheel fits on the side: " + _hands().problem)
	await _click(MOUSE_BUTTON_LEFT)
	_expect(_plan().size() == before + 1, "left click sticks it on")
	_expect(is_equal_approx(_plan()[-1].at.x, 1.01 - Placement.SINK), "it touches the side")
	await _key(KEY_Z)
	_expect(_plan().size() == before, "Z takes it off again")
	_shop()._on_part_picked("tractor_tire")
	await _key(KEY_Q)
	await _look(Vector3(3.2, 0, 0.6), Vector3(0.8, 0.0, 0.13))
	await _click(MOUSE_BUTTON_LEFT)
	_expect(not _hands().snapping and _plan().size() == before + 1, "left click works without snapping too")
	await _key(KEY_Z)
	await _key(KEY_Q)
	_shop()._on_part_picked("spike")
	await _look(Vector3(0.6, 0, -4.2), Vector3(0.3, 0.26, -1.66))
	await _click(MOUSE_BUTTON_LEFT)
	_expect((Basis.from_euler(_plan()[-1].tilt).z - Vector3.BACK).length() < 0.1, "a spike points away")
	await _click(MOUSE_BUTTON_RIGHT)
	_expect(_hands().held.is_empty(), "right click empties your hands")
	await _shoot("spiked")
	await _click(MOUSE_BUTTON_RIGHT)
	_expect(not _hands().held.is_empty(), "right click picks a part up")
	await _key(KEY_X)
	_expect(_plan().size() == before, "X throws it away")


func _check_steering() -> void:
	var before := _plan().size()
	var driver := PlanTree.find_type(_plan(), "driver")
	_shop()._on_part_picked("race_wheel")
	await _look(Vector3(2.4, 0, 1.6), Vector3(0.0, 0.11, 0.3))
	_expect("seat" in _hands().problem, "a steering wheel needs a seat")
	await _look(Vector3(2.4, 0, 1.6), _plan()[driver].at)
	await _shoot("holding_steering")
	_expect(_hands().problem == "", "pointing at who sits there works: " + _hands().problem)
	await _click(MOUSE_BUTTON_LEFT)
	_expect(_hands().held.is_empty() and _plan().size() == before, "it takes the place of the old one")
	_expect(_plan()[DriverSeat.find_wheel(_plan())].type == "race_wheel", "and it is the one you held")
	await _shoot("race_wheel")
	await _look(Vector3(2.0, 0, 1.4), _plan()[DriverSeat.find_wheel(_plan())].at)
	await _click(MOUSE_BUTTON_RIGHT)
	_expect(not _hands().held.is_empty() and _hands().held.def().is_steering(), "you can pick it up")
	await _look(Vector3(2.4, 0, 0.4), _plan()[PlanTree.find_type(_plan(), "little_guy")].at)
	await _click(MOUSE_BUTTON_LEFT)
	driver = PlanTree.find_type(_plan(), "driver")
	_expect(_plan()[driver].at.z < 0.0, "putting it on the other seat moves the driver there")
	await _shoot("swapped_seats")
	await _key(KEY_Z)
	await _key(KEY_Z)
	_expect(_plan()[DriverSeat.find_wheel(_plan())].type == DriverSeat.FREE, "Z undoes both")


func _check_moving() -> void:
	var guy := PlanTree.find_type(_plan(), "little_guy")
	var before := _plan()[guy].at
	await _look(Vector3(2.4, 0, 0.4), before)
	await _click(MOUSE_BUTTON_RIGHT)
	_expect(_hands().held.parts.size() == 2, "a seat is picked up with whoever sits on it")
	await _look(Vector3(2.4, 0, -1.6), Vector3(0.0, 0.11, -1.0))
	await _wheel(6)
	await _shoot("moving_seat")
	_expect(_hands().problem == "", "the seat fits in front: " + _hands().problem)
	await _click(MOUSE_BUTTON_LEFT)
	guy = PlanTree.find_type(_plan(), "little_guy")
	_expect(_plan()[guy].at.z < before.z - 0.5, "the Little Guy moved with his seat")
	_expect(absf(_plan()[guy].tilt.y - PI / 2.0) < 0.01, "scrolling turned him sideways")
	var size := _plan().size()
	await _look(Vector3(2.4, 0, -1.6), _plan()[guy].at)
	await _key(KEY_X)
	_expect(_plan().size() == size, "nobody can be thrown away")


func _check_warnings() -> void:
	_expect(not CartCheck.of(_plan()).is_unbalanced, "the starting cart is balanced")
	_shop().edit_wanted.emit(["add", "banana_base", Vector3.ZERO, Vector3.ZERO, _plan()[0].id])
	await _wait(4)
	_shop()._on_part_picked("pole")
	await _look(Vector3(0.5, 0, -4.4), Vector3(0.0, 0.0, -1.65))
	await _click(MOUSE_BUTTON_LEFT)
	var tip := _plan()[-1].at + Vector3(0, 0.07, -0.9)
	_shop()._on_part_picked("counterweight")
	await _look(Vector3(2.0, 0, -4.4), tip)
	await _shoot("overloading")
	for i in 3:
		await _look(Vector3(2.0, 0, -4.4), tip + Vector3(0, 0, i * 0.5))
		await _click(MOUSE_BUTTON_LEFT)
	await _click(MOUSE_BUTTON_RIGHT)
	var check := CartCheck.of(_plan())
	_expect(check.is_unbalanced and "Front-heavy" in check.warnings[0], "weight on a long pole is front-heavy")
	_expect(not check.overloaded.is_empty(), "the pole is overloaded")
	await _look(Vector3(4.0, 0, -4.0), Vector3(0, 0, -1.5))
	await _shoot("front_heavy")


func _check_done() -> void:
	var size := _plan().size()
	await _key(KEY_ENTER)
	_expect(_game.build.is_open(), "Enter doesn't end building any more")
	var lever: LeverCorner = _shop().lever
	await _shoot("lever_hint_far")
	await _look(LeverCorner.PLACE + Vector3(0.2, 0, 1.6), LeverCorner.PLACE + Vector3.UP * 0.2)
	await _shoot("lever")
	await _key(KEY_E)
	_expect(lever.is_counting() and lever.lever.is_pulled, "E pulls the lever")
	await _wait(70)
	await _shoot("counting")
	await _look(Vector3(2.7, 0, 2.2), Workshop.STAND)
	await _key(KEY_E)
	_expect(not lever.is_counting() and not _shop()._panel.is_open(), "E stops it again, wherever you are")
	await _wait(200)
	_expect(_game.build.is_open(), "and then nobody leaves")
	await _key(KEY_E)
	_expect(_shop()._panel.is_open(), "E opens the shop again")
	lever.wanted.emit(true)
	await _wait(60)
	await _shoot("counting_in_shop")
	await _wait(125)
	_expect(not _game.build.is_open() and _game.run.player.parts.size() == size, "the countdown puts the cart on the hill")
	_expect(_game.run.phase == CrashRun.Phase.READY, "you get a moment to look")
	await _shoot("ready")
	await _wait(250)
	_expect(_game.run.phase == CrashRun.Phase.RIDE, "and then it leaves by itself")
	await _shoot("left")
