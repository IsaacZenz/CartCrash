class_name LessonPairTest
extends OutfitTest
## Checks between two copies of the game that a friend who joins in a later round learns their own
## job, while the host, who knows it all, sees nothing. tools/check.sh starts both.
## The host gets --lessons-host=24690, the friend gets --lessons-join=127.0.0.1:24690

const LATER_ROUND := 7


static func from_command_line(game: Node) -> LessonPairTest:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--lessons-"):
			return LessonPairTest.new(game)
	return null


func _init(game: Node) -> void:
	super(game)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--lessons-join="):
			_address = arg.get_slice("=", 1)
			_is_friend = true
		elif arg.begins_with("--lessons-host="):
			_game.online.connection.port = int(arg.get_slice("=", 1))
			_game.duel.first_rival = LATER_ROUND


func follow(run: CrashRun) -> void:
	if not _is_friend:
		run.player_pilot = AimingPilot.new(run.rival, 0.0)


func _ready() -> void:
	await _wait(30)
	if _is_friend:
		await _be_friend()
	else:
		await _be_host()
	_finish("LESSONPAIR")


func _be_host() -> void:
	_game.online.host()
	_game.open_build()
	await _until(func() -> bool: return FRIEND_PLAYS in Crew.cast, "a friend joins in a later round")
	await _until(func() -> bool: return _game.run.phase == CrashRun.Phase.RIDE, "and pulls the lever")
	await _until(func() -> bool: return _game.run.phase == CrashRun.Phase.SCAVENGE, "the carts crash")
	_expect(_says() == "", "nobody tells the host what to do")
	await _until(func() -> bool: return _game.online.connection.friends().is_empty(), "the friend leaves")


func _be_friend() -> void:
	LessonBook.path = "user://test_lessons_friend.save"
	LessonBook.is_on = true
	LessonBook._is_loaded = true
	await get_tree().create_timer(2.0).timeout
	_game.online.joined.connect(func() -> void: _game.door.pick(FRIEND_PLAYS))
	_game.online.join(_address)
	await _until(func() -> bool: return "walk" in _says(), "a friend learns to walk in round eight")
	LessonBook.learn("walk")
	await _until(func() -> bool: return "scrap shop" in _says(), "and about the shop")
	_game.build.workshop.edit_wanted.emit(["add", "low_board", Vector3(0, 0.26, 0.5), Vector3.ZERO, 1])
	await _until(func() -> bool: return "lever" in _says(), "and the lever")
	_game.build.workshop.lever.wanted.emit(true)
	await _until(func() -> bool: return "lean" in _says(), "beside the driver they learn to lean")
	_hold_key(KEY_A, true)
	await _until(func() -> bool: return "Little Guy" in _says(), "then what it is about")
	_hold_key(KEY_A, false)
	_expect(_arrow().visible, "with an arrow")
	await _until(func() -> bool: return "scrap" in _says(), "then to grab scrap")
	_expect(_arrow().visible, "with an arrow, without the host's list of it")
	_expect(not LessonBook.is_learned("steer"), "steering is for when they drive")
	_game.online.leave()
	LessonBook.is_on = false
	DirAccess.remove_absolute(LessonBook.path)


func _says() -> String:
	return _game._teacher._slip._words


func _arrow() -> PointerArrow:
	return _game._teacher._slip._arrow
