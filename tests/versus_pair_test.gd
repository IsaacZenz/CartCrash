class_name VersusPairTest
extends OutfitTest
## Plays a versus duel between two copies of the game: the friend drives the red cart, both have to be
## ready, and both count the same score. tools/check.sh starts both.
## The host gets --versus-host=24730, the friend gets --versus-join=127.0.0.1:24730, and a third copy
## that also gets --late finds out that the duel is full.

const LONGEST_RIDE := 60.0

## How many runs looked the same as on the host, out of how many.
var _tally := [0, 0]


static func from_command_line(game: Node) -> VersusPairTest:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--versus-host=") or arg.begins_with("--versus-join="):
			return VersusPairTest.new(game)
	return null


func _init(game: Node) -> void:
	super(game)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--versus-join="):
			_address = arg.get_slice("=", 1)
			_is_friend = true
		elif arg.begins_with("--versus-host="):
			_game.online.connection.port = int(arg.get_slice("=", 1))


func _ready() -> void:
	RenderingServer.render_loop_enabled = _shots == ""
	await _wait(30)
	if "--late" in OS.get_cmdline_user_args():
		await _be_late()
	elif _is_friend:
		await _be_friend()
	else:
		await _be_host()
	_finish("VERSUS")


func _be_host() -> void:
	_game.door.versus_chosen.emit()
	_game.online.host()
	await _wait(10)
	await _key(KEY_SPACE)
	_expect(_is_in(CrashRun.Phase.READY), "nobody can start without a friend")
	await _shoot("waiting")
	await _until(func() -> bool: return Crew.casts[Teams.RED] == [FRIEND_PLAYS], "the friend gets the red cart")
	await _until(func() -> bool: return _carts()[Teams.RED] == 1, "the friend picks another cart")
	_expect(_carts()[Teams.BLUE] == 0, "and the host keeps theirs")
	await _key(KEY_B)
	_expect(_carts() == {Teams.BLUE: 1, Teams.RED: 1}, "the host picks another one too")
	await _key(KEY_SPACE)
	_expect(_is_in(CrashRun.Phase.READY), "it waits until the friend is ready as well")
	await _until(_is_in.bind(CrashRun.Phase.RIDE), "both are ready, so the ride starts")
	var run: CrashRun = _game.run
	await _until(func() -> bool: return run.red.steer == -1.0, "the friend steers the red cart")
	_expect(run.blue.steer == 0.0, "and only that one")
	await _wait_for_result()
	await get_tree().create_timer(VersusGame.BREATHER + 1.0).timeout
	var score := Bout.score_after(run)
	await _key(KEY_SPACE)
	_expect(_game.run != run and _game.run.setup.versus.score == score, "the next round has the new score")
	_expect(Bout.champion({Teams.BLUE: 2, Teams.RED: 2}) == "", "two wins aren't enough")
	_expect(Bout.champion({Teams.BLUE: 2, Teams.RED: 3}) == Teams.RED, "three are")
	await _until(func() -> bool: return Crew.casts[Teams.RED].is_empty(), "the friend leaves")
	await _wait(5)
	_expect(_game.run.setup.versus.score == {Teams.BLUE: 0, Teams.RED: 0}, "and the score starts over")
	_game.go_home()
	await _wait(5)
	_expect(not _game.versus.is_on() and _game.online.connection.most_friends == Connection.MOST_FRIENDS,
		"the normal game is back")
	_expect(Crew.is_computer(Teams.RED), "with the computer's rivals")


func _be_friend() -> void:
	await get_tree().create_timer(2.0).timeout
	_game.online.joined.connect(func() -> void: _game.door.pick(FRIEND_PLAYS))
	_game.online.show.compared.connect(func(same: int, runs: int) -> void: _tally = [same, runs])
	_game.online.join(_address)
	await _until(func() -> bool: return Teams.mine == Teams.RED and _game.versus.is_on(), "the friend is on the red team")
	await _until(func() -> bool: return Crew.cast == [FRIEND_PLAYS], "as who they picked")
	# Time for the one who is late.
	await get_tree().create_timer(3.0).timeout
	_expect(_game.run.mine() == _game.run.red, "the red cart is theirs")
	await _key(KEY_B)
	await _until(func() -> bool: return _carts() == {Teams.BLUE: 1, Teams.RED: 1}, "both picked another cart")
	await _until(func() -> bool: return _game.versus.ready_people == ["hank"], "the host is ready")
	await _wait(5)
	await _shoot("ready")
	await _key(KEY_SPACE)
	await _until(_is_in.bind(CrashRun.Phase.RIDE), "the ride starts here too")
	_hold_key(KEY_A, true)
	await get_tree().create_timer(0.7).timeout
	_hold_key(KEY_A, false)
	await get_tree().create_timer(2.0).timeout
	await _shoot("ride")
	await _wait_for_result()
	await _wait(5)
	await _shoot("result")
	var run: CrashRun = _game.run
	var score := Bout.score_after(run)
	await _until(func() -> bool: return _game.run != run, "the next round comes")
	_expect(_game.run.setup.versus.score == score, "both counted the same score")
	_expect(_tally == [1, 1], "and saw the same crash")
	_game.online.leave()
	await _wait(5)
	_expect(Teams.mine == Teams.BLUE and not _game.versus.is_on(), "at home you have the blue cart again")


func _be_late() -> void:
	await get_tree().create_timer(4.0).timeout
	_game.online.join(_address)
	await get_tree().create_timer(4.0).timeout
	_expect(not _game.online.is_guest(), "there is no room for a third player")


func _wait_for_result() -> void:
	_patience = LONGEST_RIDE
	await _until(_is_in.bind(CrashRun.Phase.RESULT), "the ride ends")


func _carts() -> Dictionary:
	return _game.run.setup.versus.carts


func _is_in(phase: CrashRun.Phase) -> bool:
	return _game.run.phase == phase
