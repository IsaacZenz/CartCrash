class_name ComputerTest
extends PretendBuilder
## Checks the tricks of rival carts, when the rival fires, and the old computer that warns about them.
## godot --headless --fixed-fps 60 -- --computer


static func from_command_line(game: Node) -> ComputerTest:
	return ComputerTest.new(game) if "--computer" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	seed(4)
	_game.duel.rng.seed = 4
	await _wait(5)
	RenderingServer.render_loop_enabled = false
	_check_picking()
	for trick: String in RivalTricks.FIRST:
		_check_cart(trick)
	_check_sending()
	await _check_computer()
	_finish("COMPUTER")


func _check_picking() -> void:
	var rng := RandomNumberGenerator.new()
	_expect(RivalTricks.pick(rng, 0) == "", "the first rival has no trick")
	for trick: String in RivalTricks.FIRST:
		_expect(RivalTricks.pick(rng, RivalTricks.FIRST[trick]) == trick, "you meet the %s on time" % trick)
		_expect(DangerIcon.has_picture(trick), "and there is a picture of it")
		_expect(not Level.new(RivalTricks.FIRST[trick]).is_boss, "and it isn't a boss's turn")
	_expect(DangerIcon.has_picture(RivalTricks.BOSS), "there is a picture for a boss")
	var last := ""
	var repeats := 0
	var seen := {}
	for i in 200:
		var trick := RivalTricks.pick(rng, 30, last)
		repeats += int(trick == last)
		seen[trick] = true
		last = trick
	_expect(repeats == 0 and seen.size() == RivalTricks.FIRST.size(), "later all of them come, never twice in a row")


func _check_cart(trick: String) -> void:
	for crew: int in [1, 4]:
		for seed_number in 6:
			var rng := RandomNumberGenerator.new()
			rng.seed = seed_number
			var plan: Array[PlannedPart] = RivalCarts.make(rng, crew, 7, "", trick).plan
			var check := CartCheck.of(plan)
			var is_odd := not PlanTree.is_sound(plan) or check.wheels_down < 4 or check.is_unbalanced and trick != "tower"
			if is_odd or PlanTree.passengers(plan).size() != crew - 1:
				_expect(false, "the %s is a cart that rolls: %s" % [trick, check.warnings])
			for row: Array in RivalTricks.PARTS[trick]:
				if PlanTree.find_type(plan, row[0]) < 0:
					_expect(false, "the %s has a %s" % [trick, row[0]])


## A friend's computer has to warn about the same thing.
func _check_sending() -> void:
	_game.duel.go_to(7)
	_game.begin_run()
	var setup: RunSetup = _game.run.setup
	_expect(setup.trick == "cannon", "the run knows the trick: " + setup.trick)
	_expect(RunCodec.unpack(RunCodec.pack(setup, _game.duel), Duel.new()).trick == "cannon", "and friends hear it")


func _check_computer() -> void:
	for beaten: int in [0] + RivalTricks.FIRST.values() + [4]:
		_game.duel.go_to(beaten)
		_game.begin_run()
		_game.open_build()
		await _wait(5)
		var computer := _shop().computer
		await _stand_at(computer)
		if beaten == 0:
			await _check_sitting(computer)
		await _key(KEY_E)
		await _wait(80)
		_expect(computer.is_open(), "rival %d: you sit at the computer" % beaten)
		var trick: String = _game.duel.trick
		_expect(computer.screen._icon._trick == trick, "it warns about: " + trick)
		var shown: Array = computer.screen.stage._table.get_children().filter(func(n: Node) -> bool: return n is Cart)
		_expect(shown.size() == 1 and shown[0].parts.size() == _game.run.setup.rival_plan.size(), "and shows their cart")
		await _shoot("screen_" + (trick if trick else "nothing"))
		await _key(KEY_E)
		await _wait(30)


func _check_sitting(computer: ComputerCorner) -> void:
	_expect(computer.hint() != "", "it says what E does")
	await _shoot("computer")
	for key: Key in [KEY_ESCAPE, KEY_E]:
		await _key(KEY_E)
		await _wait(30)
		_expect(computer.is_open() and not _shop()._builder.has_control, "E sits down")
		_expect(get_viewport().get_camera_3d() == computer._camera, "in front of the screen")
		await _key(key)
		await _wait(40)
		_expect(not computer.is_open() and _shop()._builder.has_control, "and a key gets you up again")
		_expect(get_viewport().get_camera_3d() == _shop()._builder.camera, "with your own eyes back")
		_expect(not _game.pause.menu.visible, "without opening the pause menu")
	_shop()._builder.position = Vector3(0, 0, 4)
	await _wait(2)
	_expect(computer.hint() == "", "from afar E does nothing")
	await _stand_at(computer)


func _stand_at(computer: ComputerCorner) -> void:
	var builder := _shop()._builder
	builder.position = ComputerCorner.PLACE + computer.basis.z * 1.5
	builder.velocity = Vector3.ZERO
	builder.face(ComputerCorner.PLACE + Vector3.UP * 1.05)
	builder.reset_physics_interpolation()
	await _wait(8)
