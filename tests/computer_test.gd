class_name ComputerTest
extends PretendBuilder
## Checks the carts of all rivals, when the rival fires, and the old computer that warns about them.
## godot --headless --fixed-fps 60 -- --computer


static func from_command_line(game: Node) -> ComputerTest:
	return ComputerTest.new(game) if "--computer" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	seed(4)
	_game.duel.rng.seed = 4
	await _wait(5)
	RenderingServer.render_loop_enabled = false
	_check_picking()
	for place: String in CartBook.PLACES:
		for title: String in CartBook.PLACES[place]:
			_check_cart(place, title)
	_check_cover()
	_check_sending()
	await _check_computer()
	_finish("COMPUTER")


func _check_picking() -> void:
	var met: Array[String] = []
	var homes := {}
	for number in Level.ORDER.size() * Level.RIVALS_EACH:
		var level := Level.new(number)
		var title := CartBook.pick(_game.duel.rng, level, met)
		_expect((title == CartBook.BOSS) == level.is_boss, "only the fifth is a boss")
		if not level.is_boss and number > 0:
			_expect(number == 1 or title not in homes, "rival %d has a new cart: %s" % [number, title])
			homes[title] = true
			_expect(CartBook.home_of(title) == Level.ORDER[number / Level.RIVALS_EACH], title + " is from there")
	_expect(homes.size() == 27, "27 carts on the way through: %d" % homes.size())
	var level := Level.new(6)
	var last := ""
	for i in 40:
		var title := CartBook.pick(_game.duel.rng, level, met)
		_expect(i % 4 == 0 or title != last, "not the same again")
		last = title


func _check_cart(place: String, title: String) -> void:
	var is_boss := title == CartBook.BOSS
	var level := Level.new(Level.ORDER.find(place) * Level.RIVALS_EACH + (Level.RIVALS_EACH - 1 if is_boss else 2))
	for crew: int in [1, 2, 3, 4]:
		for seed_number in 4:
			var rng := RandomNumberGenerator.new()
			rng.seed = seed_number
			var rival := LevelCarts.make(rng, crew, level, title)
			var plan: Array[PlannedPart] = rival.plan
			var check := CartCheck.of(plan)
			var can_roll := PlanTree.is_sound(plan) and check.wheels_down >= 4 and not check.is_unbalanced
			_expect(can_roll, "%s, %s rolls: %s" % [place, title, check.warnings])
			_expect(PlanTree.passengers(plan).size() == crew - 1, title + " has room for everyone")
			_expect(DangerIcon.has_picture(rival.trick), "and there is a picture of " + rival.trick)
			var seat := plan[plan[PlanTree.find_type(plan, "little_guy")].parent]
			_expect(seat.def().has_belt or seat.at.y < 0.5 and seat.at.z > -0.7, title + ": no loose seat in front or up high")
			_expect(_crowding(plan) == "", "%s, %s with %d: %s" % [place, title, crew, _crowding(plan)])


## Who sits inside something, or "".
func _crowding(plan: Array[PlannedPart]) -> String:
	for i in plan.size():
		if not FitRules.is_person(plan[i]):
			continue
		for j in range(Blueprint.DECK_PIECES, plan.size()):
			var other := plan[j]
			var is_theirs := i == j or plan[i].parent == j or other.def().is_steering()
			if not is_theirs and FitRules._overlap(plan[i], other):
				return "%s and %s" % [plan[i].type, other.type]
	return ""


## Some carts keep an arm off the Little Guy, but not all of them.
func _check_cover() -> void:
	var covered := 0
	for place: String in CartBook.PLACES:
		var here := 0
		for title: String in CartBook.PLACES[place]:
			var level := Level.new(Level.ORDER.find(place) * Level.RIVALS_EACH + 2)
			if title != CartBook.BOSS:
				here += int(CartCover.has_roof(LevelCarts.make(_game.duel.rng, 1, level, title).plan))
		_expect(here < 3, "%s leaves some open from above: %d covered" % [place, here])
		covered += here
	_expect(covered > 6, "%d carts have a roof" % covered)


## A friend's computer has to warn about the same thing.
func _check_sending() -> void:
	_game.duel.only_rival = "Sand Fort"
	_game.duel.go_to(16)
	_game.duel.only_rival = ""
	_game.begin_run()
	var setup: RunSetup = _game.run.setup
	_expect(setup.trick == "cannon", "the run knows the trick: " + setup.trick)
	_expect(RunCodec.unpack(RunCodec.pack(setup, _game.duel), Duel.new()).trick == "cannon", "and friends hear it")


func _check_computer() -> void:
	for beaten: int in [0, 1, 7, 16, 26, 31, 34]:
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
		await _shoot("screen_%d" % beaten)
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
