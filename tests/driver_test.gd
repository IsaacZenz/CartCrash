class_name DriverTest
extends OutfitTest
## Checks between two copies of the game that a friend can take the wheel: they steer and brake, the host
## leans instead, and the host gets the wheel back when they leave. tools/check.sh starts both.
## The host gets --driver-host=24710, the friend gets --driver-join=127.0.0.1:24710


static func from_command_line(game: Node) -> DriverTest:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--driver-"):
			return DriverTest.new(game)
	return null


func _init(game: Node) -> void:
	super(game)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--driver-join="):
			_address = arg.get_slice("=", 1)
			_is_friend = true
		elif arg.begins_with("--driver-host="):
			_game.online.connection.port = int(arg.get_slice("=", 1))


func _ready() -> void:
	await _wait(30)
	if _is_friend:
		await _be_friend()
	else:
		await _be_host()
	_finish("DRIVERS")


func _be_host() -> void:
	_game.online.host()
	_game.open_build()
	await _wait(5)
	_expect(_names() == [], "alone there are no names over the seats")
	await _until(func() -> bool: return FRIEND_PLAYS in _game.duel.cast, "a friend joins")
	await _until(_drives.bind(FRIEND_PLAYS), "the friend takes the wheel")
	await _until(_drives.bind(_me()), "and gives it back")
	# Time for the friend to look around.
	await get_tree().create_timer(1.5).timeout
	_give_wheel_to("passenger")
	await _until(_drives.bind(FRIEND_PLAYS), "the host can give it to the friend too")
	await _until(func() -> bool: return _names() == ["Dolores drives", "Hank"], "the names say so")
	await get_tree().create_timer(0.5).timeout
	_game.build.finish()
	await _until(_is_in.bind(CrashRun.Phase.RIDE), "the ride starts")
	_hold_key(KEY_D, true)
	var run: CrashRun = _game.run
	_expect(run.my_seat == "passenger", "the host sits beside the driver")
	await _until(func() -> bool: return run.blue.steer == -1.0, "the friend steers to the left")
	_expect(run.blue.lean_of("passenger") == 1.0, "while the host leans to the right")
	await _until(func() -> bool: return run.blue.braking, "the friend brakes")
	_hold_key(KEY_D, false)
	# The rest of the ride takes long, and other tests do that.
	run.start_scavenge()
	await _check_feet(run)
	run.scavenge.finish()
	await _wait(5)
	_game.next_run()
	_game.open_build()
	await _until(func() -> bool: return _game.online.connection.friends().is_empty(), "the friend leaves")
	await _wait(5)
	_expect(_drives(_me()) and _game.online.casting.my_seat() == Crew.DRIVER, "and the host has the wheel back")


func _be_friend() -> void:
	await get_tree().create_timer(2.0).timeout
	_game.online.joined.connect(func() -> void: _game.door.pick(FRIEND_PLAYS))
	_game.online.join(_address)
	await _until(func() -> bool: return _game.build.is_open() and _me() == FRIEND_PLAYS, "building starts")
	await _wait(5)
	_expect(_names() == ["Dolores", "Hank drives"], "the names say that the host drives")
	var chair := _chair_of(FRIEND_PLAYS)
	_give_wheel_to("passenger")
	await _until(_drives.bind(FRIEND_PLAYS), "the steering wheel on your seat makes you the driver")
	await get_tree().create_timer(0.5).timeout
	_expect(_chair_of(FRIEND_PLAYS).is_equal_approx(chair), "and you stay in your seat")
	_game.build.workshop.edit_wanted.emit(["undo"])
	await _until(func() -> bool: return not _drives(FRIEND_PLAYS), "undo gives it back")
	await get_tree().create_timer(0.5).timeout
	_expect(_chair_of(FRIEND_PLAYS).is_equal_approx(chair), "and everyone still sits where they sat")
	await _until(_drives.bind(FRIEND_PLAYS), "the host hands it over")
	await _until(_is_in.bind(CrashRun.Phase.RIDE), "the ride starts here too")
	_expect(_game.run.my_seat == Crew.DRIVER, "in the driver's seat")
	_hold_key(KEY_A, true)
	await get_tree().create_timer(0.7).timeout
	_hold_key(KEY_S, true)
	await get_tree().create_timer(0.7).timeout
	_hold_key(KEY_S, false)
	_hold_key(KEY_A, false)
	await _until(_is_in.bind(CrashRun.Phase.SCAVENGE), "and ends")
	_game.camera.look.pause(false)
	_game._feet.input.jumps += 1
	await _until(func() -> bool: return _game.build.is_open(), "building starts again")
	_expect(_drives(FRIEND_PLAYS), "the friend still drives")
	await get_tree().create_timer(1.0).timeout
	_game.online.leave()


## Whoever drove gets up as the driver, and both walk themselves.
func _check_feet(run: CrashRun) -> void:
	_expect(run.feet.blue["passenger"] == _game._feet.input, "the host walks as the one beside the driver")
	var friend: int = _game.online.connection.friends()[0]
	_expect(run.feet.blue[Crew.DRIVER] == _game.online._line.feet_of(friend), "and the friend as the driver")
	await _until(func() -> bool: return run.feet.blue[Crew.DRIVER].jumps > 0, "whose keys arrive")


## What sticking the steering wheel on this friend's seat asks for.
func _give_wheel_to(who: String) -> void:
	var plan: Array[PlannedPart] = _game.build.workshop.plan
	var seat := plan[plan[PlanTree.find_type(plan, who)].parent]
	var wheel := plan[DriverSeat.find_wheel(plan)]
	_game.build.workshop.edit_wanted.emit(["move", wheel.id, seat.at, Vector3.ZERO, seat.id])


func _chair_of(person: String) -> Vector3:
	var plan: Array[PlannedPart] = _game.build.workshop.plan
	return plan[PlanTree.find_type(plan, Crew.SEATS[Crew.cast.find(person)])].at


## What hangs over the seats, in the order of the alphabet.
func _names() -> Array:
	var labels: Array = _game.build.workshop.cart.find_children("*", "Label3D", true, false)
	var words := labels.map(func(label: Label3D) -> String: return label.text)
	words.sort()
	return words


func _me() -> String:
	return _game.online.casting.my_person()


func _drives(person: String) -> bool:
	return Crew.cast[0] == person


func _is_in(phase: CrashRun.Phase) -> bool:
	return not _game.build.is_open() and _game.run.phase == phase
