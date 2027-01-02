class_name LessonTest
extends PretendBuilder
## Plays the first round as someone who knows nothing, and checks that each lesson comes, points at
## the right thing, and goes once it's done. With --shots it also takes a picture of each.
## godot --headless --fixed-fps 60 -- --lessons

var _slip: LessonSlip


static func from_command_line(game: Node) -> LessonTest:
	return LessonTest.new(game) if "--lessons" in OS.get_cmdline_user_args() else null


func follow(run: CrashRun) -> void:
	run.pilots.blue = AimingPilot.new(run.red, 0.0)


func _ready() -> void:
	seed(3)
	_game.duel.rng.seed = 3
	_slip = _game._teacher._slip
	await _wait(5)
	RenderingServer.render_loop_enabled = false
	await _check_off()
	_start_learning()
	await _check_building()
	await _check_ride()
	await _check_scrap()
	await _check_again()
	_check_book()
	LessonBook.is_on = false
	DirAccess.remove_absolute(LessonBook.path)
	_finish("LESSONS")


func _check_off() -> void:
	_game.open_build()
	await _wait(10)
	_expect(_says() == "", "nothing shows to someone who knows it all")


func _start_learning() -> void:
	LessonBook.path = "user://test_lessons.save"
	LessonBook.is_on = true
	LessonBook._told = {}
	LessonBook._is_loaded = true
	LessonBook.edition += 1


func _check_building() -> void:
	await _wait(5)
	_expect("walk" in _says(), "first you learn to walk: " + _says())
	await _shoot("1_walk")
	_hold_key(KEY_S, true)
	await _wait(80)
	_hold_key(KEY_S, false)
	await _wait(60)
	_expect("scrap shop" in _says(), "then to get a part: " + _says())
	await _look(Vector3(0, 0, 3.4), Vector3(0, 0.4, 0))
	await _shoot("2_shop_behind")
	await _look(Vector3(2.2, 0, 2.6), Workshop.STAND)
	await _shoot("2_shop")
	_shop()._on_part_picked("low_board")
	await _look(Vector3(3.2, 0, 0.6), Vector3(0.4, 0.05, 0.0))
	_expect("stick it on" in _says(), "then where it goes: " + _says())
	await _shoot("3_stick")
	_shop().edit_wanted.emit(["add", "low_board", Vector3(0, 0.26, 0.5), Vector3.ZERO, _plan()[0].id])
	_hands().put_back()
	await _wait(60)
	_expect("lever" in _says(), "then how to start: " + _says())
	await _look(LeverCorner.PLACE + Vector3(0.3, 0, 3.0), LeverCorner.PLACE)
	await _shoot("4_lever")
	_shop().lever.wanted.emit(true)
	await _wait(5)
	_expect(LessonBook.is_learned("lever"), "and the lever is learned")


func _check_ride() -> void:
	while _game.run.phase != CrashRun.Phase.RIDE:
		await _wait(1)
	await _wait(20)
	_expect("steer" in _says(), "the driver learns to steer: " + _says())
	await _shoot("5_steer")
	_hold_key(KEY_A, true)
	await _wait(40)
	_hold_key(KEY_A, false)
	await _wait(50)
	_expect("Little Guy" in _says(), "and what it is about: " + _says())
	_expect(_slip._arrow.visible, "with an arrow over their Little Guy")
	await _shoot("6_goal")
	while _game.run.phase != CrashRun.Phase.CRASH:
		await _wait(1)
	await _wait(50)
	_expect(_says() == "" and not _slip._arrow.visible, "nothing is in the way of the crash")


func _check_scrap() -> void:
	var run: CrashRun = _game.run
	while run.phase != CrashRun.Phase.SCAVENGE:
		await _wait(1)
	var me: Scavenger = run.scavenge.people[0]
	me.walker.lose([] as Array[String])
	_expect(LessonBook.is_learned("walk") and not LessonBook.is_learned("grab"), "you don't learn to walk twice")
	while me.walker.is_down or _says() == "":
		await _wait(1)
	_expect("scrap" in _says() and _slip._arrow.visible, "on foot you grab scrap: " + _says())
	await _shoot("7_grab")
	await _stand_at(me, run.get_children().filter(func(node: Node) -> bool:
		return node is LooseScrap and node.visible and node.linear_velocity.length() < 0.5)[0].global_position)
	await _click(MOUSE_BUTTON_RIGHT)
	await _wait(60)
	_expect(LessonBook.is_learned("grab") and _slip._arrow.visible, "then an arrow shows your bin")
	_expect(_slip._arrow._spot.distance_to(run.crowd.bins.blue.global_position) < 3.0, "right above it")
	await _shoot("8_bin")
	await _stand_at(me, _ground().on_ground(ScrapBin.PLACES.blue.x + 1.8, ScrapBin.PLACES.blue.y))
	await _wait(60)
	_expect("hit" in _says(), "last, you learn to hit: " + _says())
	await _shoot("9_hit")
	await _click(MOUSE_BUTTON_LEFT)
	await _wait(60)
	_expect(_says() == "" and LessonBook.is_finished(), "and then you know everything")
	run.scavenge.finish()
	await _wait(5)


func _check_again() -> void:
	_game.open_build()
	await _wait(10)
	_expect(_says() == "", "the next round has no lessons")
	LessonBook.switch()
	await _wait(5)
	_expect("walk" in _says(), "turning the tips on starts them again")
	LessonBook.switch()
	await _wait(5)
	_expect(_says() == "", "and turning them off stops them")


func _check_book() -> void:
	LessonBook._told = {}
	for i in LessonBook.TIMES:
		_expect(not LessonBook.is_learned("hit"), "you are told again, %d" % i)
		LessonBook.tell("hit")
	LessonBook._told = {}
	LessonBook._is_loaded = false
	_expect(LessonBook.is_learned("hit") and not LessonBook.is_learned("bin"), "but not forever, and it's saved")


## What the slip says now, or "".
func _says() -> String:
	return _slip._words


func _stand_at(me: Scavenger, spot: Vector3) -> void:
	me.walker.position = _ground().on_ground(spot.x, spot.z + 0.5)
	me.walker.velocity = Vector3.ZERO
	me.walker.reset_physics_interpolation()
	await _wait(6)
