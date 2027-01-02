class_name ReplayPairTest
extends OutfitTest
## Checks between two copies of the game that a friend can watch the crash again too, from what the host sent, and
## that the theatre closes when the host goes on. tools/check.sh starts both.
## The host gets --replays-host=24740, the friend gets --replays-join=127.0.0.1:24740

const SCAVENGE := 6.0

var _run: CrashRun


static func from_command_line(game: Node) -> ReplayPairTest:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--replays-"):
			return ReplayPairTest.new(game)
	return null


func _init(game: Node) -> void:
	super(game)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--replays-join="):
			_address = arg.get_slice("=", 1)
			_is_friend = true
		elif arg.begins_with("--replays-host="):
			_game.online.connection.port = int(arg.get_slice("=", 1))


func follow(run: CrashRun) -> void:
	_run = run
	if not _is_friend:
		run.pilots.blue = AimingPilot.new(run.red, 0.0)
		run.scavenge_time = SCAVENGE
		run.scavenge.bots = ["driver"]


func _ready() -> void:
	# A ride, a crash and some scrap take longer than what the other tests wait for.
	_patience = 60.0
	await _wait(30)
	if _is_friend:
		await _be_friend()
	else:
		await _be_host()
	_finish("REPLAYPAIR")


func _be_host() -> void:
	_game.online.host()
	_game.open_build()
	await _until(func() -> bool: return FRIEND_PLAYS in _cast(), "a friend joins")
	await get_tree().create_timer(1.0).timeout
	_game.build.finish()
	await _until(_is_over, "the crash is over")
	await _key(KEY_T)
	_expect(_theatre().visible, "the host watches it again")
	# Long enough for the friend to see all of theirs.
	await _until(func() -> bool: return _theatre()._is_over, "until the end")
	_expect(_theatre()._projector.player.agreed, "with the same result")
	await get_tree().create_timer(3.0).timeout
	await _key(KEY_ESCAPE)
	await _key(KEY_SPACE)
	_expect(_game.build.is_open(), "and goes on")
	await _until(func() -> bool: return _game.online.connection.friends().is_empty(), "the friend leaves")


func _be_friend() -> void:
	await get_tree().create_timer(2.0).timeout
	_game.online.joined.connect(func() -> void: _game.door.pick(FRIEND_PLAYS))
	_game.online.join(_address)
	await _until(_is_over, "the crash is over here too")
	await _key(KEY_T)
	_expect(_theatre().visible, "the friend watches it again")
	_expect(_theatre()._projector.player.run.my_seat == _run.my_seat, "from their own seat")
	await _key(KEY_RIGHT)
	await _until(func() -> bool: return _theatre()._is_over, "until the end")
	_expect(_theatre()._projector.player.agreed, "with the same result")
	await _until(func() -> bool: return not _theatre().visible, "the host goes on, which closes it")
	_expect(not get_viewport().disable_3d and Engine.time_scale == 1.0, "and the game is back")
	_game.online.leave()


func _is_over() -> bool:
	return _run is CrashRun and _run.phase == CrashRun.Phase.RESULT


func _theatre() -> Theatre:
	return _game._replays.theatre
