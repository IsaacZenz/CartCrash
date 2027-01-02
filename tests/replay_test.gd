class_name ReplayTest
extends TheatreGoer
## Records a crash, watches it again in the theatre, and checks that it goes the way it went. Also the keys there,
## and the list in the start menu. TapeTest checks the files.
## godot --headless --fixed-fps 60 -- --replays

const SCAVENGE := 8.0
## How far off a cart may be at the end, in metres. Poses are rounded a little.
const CLOSE := 0.02

var _run: CrashRun


static func from_command_line(game: Node) -> ReplayTest:
	return ReplayTest.new(game) if "--replays" in OS.get_cmdline_user_args() else null


func follow(run: CrashRun) -> void:
	_run = run


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_use_shelf("user://test_replays/")
	await _wait(5)
	RenderingServer.render_loop_enabled = _shots == ""
	await _play()
	await _check_watching()
	await _check_keys()
	await _check_views()
	await _check_end()
	await _check_menu()
	_empty_shelf()
	_finish("REPLAYS")


## One run with four people, hats, and a pause in the middle of the ride.
func _play() -> void:
	_game.duel.rng.seed = 3
	_game.duel.cast.assign(Crew.PLAYABLE.keys().slice(0, 4))
	_game.duel.start_over()
	Outfits.dress("june", {Vanity.Slot.HAT: "top_hat"})
	_game.begin_run()
	_run.pilots.blue = AimingPilot.new(_run.red, 0.0)
	_run.pilots.blue.course = _run.course
	_run.scavenge_time = SCAVENGE
	_run.scavenge.bots = Crew.SEATS
	await _wait(10)
	_game.start_ride()
	await _wait(60)
	_game.pause.open()
	await _wait(90)
	_game.pause.close()
	while _run.phase != CrashRun.Phase.RESULT:
		await _wait(1)
	Outfits.dress("june", {})
	_expect("watch again" in _game._hud._hints._shown, "after a crash you can watch it again")
	_expect(TapeShelf.paths().size() == 1, "and it is saved")
	var tape := _tape()
	print("It took %.1f s, %d packets and %d KB" % [tape.about.length / 1000.0, tape.packets.size(),
		FileAccess.get_file_as_bytes(TapeShelf.paths()[0]).size() / 1024])
	var was := Time.get_ticks_usec()
	TapeShelf.switch_star(TapeShelf.switch_star(TapeShelf.save(tape)))
	print("Saving takes %d ms" % ((Time.get_ticks_usec() - was) / 1000))
	var worst := 0
	for i in range(1, tape.packets.size()):
		worst = maxi(worst, PosePacket.time_of(tape.packets[i]) - PosePacket.time_of(tape.packets[i - 1]))
	_expect(worst < 100, "the pause isn't in it: %d ms is the longest gap" % worst)


func _check_watching() -> void:
	var before := [_run.blue.global_transform, _run.red.global_transform]
	await _key(KEY_T)
	_expect(_theatre().visible and get_viewport().disable_3d, "T opens the theatre")
	_expect(_copy().phase == CrashRun.Phase.RIDE, "and the ride starts")
	var clothes := _copy().find_children("*", "Clothes", true, false)
	_expect(clothes.any(func(each: Clothes) -> bool: return each._worn.get(Vanity.Slot.HAT) == "top_hat"),
		"june wears the hat she had on then")
	await _wait(120)
	await _shoot("ride")
	await _key(KEY_SPACE)
	var clock := _player().clock
	var still := _places(_copy())
	_expect(_projector().is_paused, "Space pauses")
	await _wait(40)
	_expect(_player().clock == clock and _places(_copy()) == still, "everything stands still")
	await _key(KEY_SPACE)
	await _wait(20)
	_expect(_player().clock > clock and _places(_copy()) != still, "and goes on")
	var after := [_run.blue.global_transform, _run.red.global_transform]
	_expect(_game.run == _run and after == before, "the game behind it didn't change")


func _check_keys() -> void:
	await _key(KEY_LEFT)
	await _key(KEY_LEFT)
	_expect(_projector().pace == 0.25 and Engine.time_scale == 0.25, "left is slow motion")
	var clock := _player().clock
	await _wait(60)
	_expect(absf(_player().clock - clock - 250.0) < 20.0, "a second of it shows a quarter second")
	await _key(KEY_R)
	_expect(_player().clock < 100.0 and _projector().pace == 0.25, "R starts over, still slow")
	for i in 9:
		await _key(KEY_RIGHT)
	_expect(_projector().pace == 4.0, "right is faster, up to 4x")
	await _key(KEY_LEFT)
	await _key(KEY_LEFT)
	await _key(KEY_H)
	_expect(not _theatre()._words.visible, "H hides the words")
	await _key(KEY_H)
	await _key(KEY_F)
	_expect(TapeShelf.is_starred(TapeShelf.paths()[0]), "F gives it a star")
	await _key(KEY_B)
	await _key(KEY_ENTER)
	_expect(_game.run == _run and not _game.build.is_open(), "other keys don't reach the game")


func _check_views() -> void:
	while _copy().phase != CrashRun.Phase.CRASH:
		await _wait(1)
	await _wait(50)
	await _shoot("crash")
	var camera := _projector().rig._camera
	for mine: bool in [true, false]:
		await _key(KEY_C)
		await _wait(30)
		var view: LittleGuyView = _projector().rig.chosen
		var spot: Node3D = view._body.torso if view._body else view._seat.visual
		_expect(spot.global_position.distance_to(camera.global_position) < 6.0, "the camera is near a Little Guy")
		_expect(camera.is_position_in_frustum(spot.global_position), "and looks at him")
		await _shoot("little_guy_%s" % ("mine" if mine else "theirs"))
	await _key(KEY_C)
	await _key(KEY_SPACE)
	var from := camera.global_transform
	_hold_key(KEY_W, true)
	_hold_key(KEY_E, true)
	await _wait(60)
	_hold_key(KEY_W, false)
	_hold_key(KEY_E, false)
	_expect(camera.position.distance_to(from.origin) > 3.0, "the free camera flies, also during a pause")
	var turn := InputEventMouseMotion.new()
	turn.screen_relative = Vector2(200, 0)
	turn.relative = turn.screen_relative
	get_viewport().push_input(turn)
	await _wait(3)
	_expect(camera.basis.z.angle_to(from.basis.z) > 0.3, "and the mouse turns it")
	await _shoot("free")
	await _key(KEY_SPACE)
	await _key(KEY_C)


func _check_end() -> void:
	await _key(KEY_RIGHT)
	while not _theatre()._is_over:
		await _wait(1)
	_expect(_player().agreed, "it ends with the same result")
	var copy := _copy()
	for pair: Array in [[copy.blue, _run.blue], [copy.red, _run.red]]:
		var off: float = pair[0].global_position.distance_to(pair[1].global_position)
		_expect(off < CLOSE, "the %s cart ends where it ended, %.3f m off" % [pair[0].parts[0].team, off])
	_expect(copy.crowd.earned == _run.crowd.earned, "and everyone got the same scrap")
	await _key(KEY_ESCAPE)
	_expect(not _theatre().visible and not get_viewport().disable_3d, "Esc goes back")
	_expect(Engine.time_scale == 1.0 and not _game.pause.menu.visible, "at normal speed, without a pause menu")
	_expect(_game.run == _run and _game._effects.can_process(), "and the game is where it was")


func _check_menu() -> void:
	_game.leave_game()
	var menu: StartMenu = _game.door.menu
	menu._open_tapes()
	await _wait(3)
	await _shoot("list")
	var row: Control = menu.tapes._rows.get_child(0)
	await _click_on(row.get_child(1))
	_expect(_theatre().visible and _player().run.blue != null, "a click in the start menu plays it")
	await _wait(10)
	await _key(KEY_ESCAPE)
	_expect(menu.visible and menu.tapes.visible, "and Esc goes back to the list")
	await _click_on(row.get_child(0) if is_instance_valid(row) else menu.tapes._rows.get_child(0).get_child(0))
	_expect(not TapeShelf.is_starred(TapeShelf.paths()[0]), "the star can go off there")


func _places(run: CrashRun) -> Array:
	return run.find_children("*", "Node3D", true, false).map(func(each: Node3D) -> Transform3D:
		return each.global_transform)
