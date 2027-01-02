class_name VersusFriends
extends VersusPairTest
## The three friends in VersusPairTest: dolores drives the red cart, gus rides along and leaves early, and
## june can't make up her mind about the team.

var _me := ""


func _init(game: Node) -> void:
	super(game)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--versus-join="):
			_address = arg.get_slice("=", 1)
		elif arg.begins_with("--as="):
			_me = arg.get_slice("=", 1)


func _play() -> void:
	# One after the other, so that it is certain who gets which team.
	await get_tree().create_timer({"dolores": 2.0, "june": 4.5, "gus": 7.0}[_me]).timeout
	_game.online.joined.connect(func() -> void: _game.door.pick(_me))
	_game.online.join(_address)
	await _until(func() -> bool: return _lobby().visible, "the lobby shows")
	_expect(not _lobby()._start.visible, "without the button to start")
	match _me:
		"dolores":
			await _be_dolores()
		"june":
			await _be_june()
		"gus":
			await _be_gus()
	_game.online.leave()
	await _wait(5)
	_expect(Teams.mine == Teams.BLUE and not _game.versus.is_on(), "at home you have the blue cart again")


func _be_dolores() -> void:
	var scores: Array = []
	_game.online.show.compared.connect(func(same: int, runs: int) -> void: scores.append([same, runs]))
	_patience = 30.0
	await _until(_is_building, "building starts")
	_expect(Teams.mine == Teams.RED and not _has(_plan()), "on the red side")
	_expect(_pile() == Bout.START, "with the same things as everyone")
	await _buy_secret()
	await get_tree().create_timer(1.0).timeout
	_pull()
	await _until(func() -> bool: return _game.build.workshop.lever._is_waiting, "the lever waits for the other team")
	await _until(func() -> bool: return _game.build.workshop.lever.is_counting(), "and both are ready")
	await _until(_is_in.bind(CrashRun.Phase.RIDE), "the ride starts here too")
	_hold_key(KEY_A, true)
	await get_tree().create_timer(0.7).timeout
	_hold_key(KEY_A, false)
	_patience = LONGEST_RIDE
	await _until(_is_in.bind(CrashRun.Phase.RESULT), "the round ends")
	var wood: int = _pile().wood
	_expect(wood >= FOUND.wood, "what the bin paid is here")
	await _until(_is_building, "everyone builds again")
	_expect(_pile().cash >= Bout.PAY, "with pay")
	_expect(scores == [[1, 1]], "both computers saw the same crash")
	await _until(_is_in.bind(CrashRun.Phase.RESULT), "the second round ends")
	await _key(KEY_T)
	var theatre: Theatre = _game._replays.theatre
	_expect(theatre.visible, "dolores watches it again")
	_expect(theatre._projector.player.run.mine() == theatre._projector.player.run.red, "from red's side")
	await _until(_is_building, "a third round")
	_expect(not theatre.visible and Teams.mine == Teams.RED, "and the theatre closes by itself")
	await get_tree().create_timer(1.0).timeout


func _be_june() -> void:
	await _until(func() -> bool: return _casts() == [["hank", "june"], ["dolores", "gus"]], "everyone is in")
	# Everyone should have seen the lobby before the host starts.
	await get_tree().create_timer(1.5).timeout
	_lobby().side_wanted.emit(_number("june"))
	await _until(func() -> bool: return Teams.mine == Teams.RED, "june is on red")
	await _until(func() -> bool: return Teams.mine == Teams.BLUE, "and on blue again")
	_patience = 30.0
	await _until(_is_building, "building starts")
	await _until(func() -> bool: return _ready_teams().has(Teams.RED), "red is ready")
	_expect(not _has(_plan()), "but nobody on blue sees what they built")
	_expect(_pile() == Bout.START, "and it cost blue nothing")
	_patience = LONGEST_RIDE
	await _until(_is_in.bind(CrashRun.Phase.RESULT), "the round ends")
	_expect(_pile().wood == Bout.START.wood, "red's scrap isn't ours")
	await _until(_is_building, "a second round")
	_expect(_game.versus.clock.left <= BuildClock.LATER, "with the same clock")
	await _until(func() -> bool: return _lobby().visible, "back in the lobby when red is empty")
	_lobby().side_wanted.emit(_number("june"))
	await _until(func() -> bool: return _is_building() and Teams.mine == Teams.RED, "the match goes on")
	_expect(_has(_plan()) or _pile().wood > Bout.START.wood, "june has what red had")
	await _until(func() -> bool: return _game.ceremony.is_on(), "the party is here too")
	_expect(_game.ceremony._stage.team == Teams.RED, "for june's team")
	await _until(func() -> bool: return _lobby().visible, "and then the lobby")
	_expect(not _game.ceremony.is_on(), "the party is over")


func _be_gus() -> void:
	_patience = 30.0
	await _until(_is_building, "building starts")
	await _until(func() -> bool: return _has(_plan()), "gus sees what dolores builds")
	_expect(_pile().wood < Bout.START.wood, "and what it cost")
	_patience = LONGEST_RIDE
	await _until(_is_in.bind(CrashRun.Phase.RESULT), "the round ends")


## Sticks it wherever it fits.
func _buy_secret() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var edit := []
	while not edit:
		edit = RandomBuilder.random_edit(_plan(), rng, SECRET)
	_game.build.workshop.edit_wanted.emit(edit)
	await _until(func() -> bool: return _has(_plan()), "dolores buys something")


func _pull() -> void:
	_game.build.workshop.lever.wanted.emit(true)


func _is_building() -> bool:
	return _game.build.is_open()


func _plan() -> Array[PlannedPart]:
	return _game.build.workshop.plan


func _pile() -> Dictionary:
	return _game.duel.shop.pile
