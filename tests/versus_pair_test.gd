class_name VersusPairTest
extends OutfitTest
## Plays a versus match between four copies of the game: teams, two workshops, levers, clock, pay, someone
## leaving, going on later, and the party. tools/check.sh starts all four.
## The host gets --versus-host=24730, and friends --versus-join=127.0.0.1:24730 --as=dolores, june or gus.
## What the friends do is in VersusFriends.

const LONGEST_RIDE := 60.0
## On the red cart only.
const SECRET := "plank"
const FOUND := {"wood": 10}
## Seconds to grab scrap, so that this doesn't take all day.
const SCAVENGE := 4.0


static func from_command_line(game: Node) -> VersusPairTest:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--versus-host="):
			return VersusPairTest.new(game)
		if arg.begins_with("--versus-join="):
			return VersusFriends.new(game)
	return null


func _init(game: Node) -> void:
	super(game)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--versus-host="):
			_game.online.connection.port = int(arg.get_slice("=", 1))


func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	MatchFile.path = MatchFile.TEST_PATH
	MatchFile.clear()
	await _wait(30)
	await _play()
	_finish("VERSUS")


func follow(run: CrashRun) -> void:
	run.scavenge_time = SCAVENGE


func _play() -> void:
	_game.door.versus_chosen.emit()
	_game.online.host()
	await _pick_teams()
	await _build_apart()
	await _ride()
	await _build_with_one_less()
	await _go_on_later()
	await _party()
	_game.go_home()
	await _wait(5)
	_expect(not _game.versus.is_on() and not _lobby().visible, "the normal game is back")
	_expect(_game.run.context.crew.is_computer(Teams.RED), "with the computer's rivals")
	_expect(_game.duel.shop.pile.cash == Shop.START.cash, "and your own cash")


func _pick_teams() -> void:
	_expect(_lobby().visible and _lobby()._start.disabled, "nobody can start alone")
	await _until(func() -> bool: return _casts() == [["hank", "june"], ["dolores", "gus"]], "four people make two teams")
	await _until(func() -> bool: return _casts() == [["hank"], ["dolores", "gus", "june"]], "june changes sides")
	_expect(_bout().shares() == {Teams.BLUE: 3, Teams.RED: 1}, "someone alone against three gets three times as much")
	_lobby().side_wanted.emit(_number("june"))
	await _until(func() -> bool: return _casts() == [["hank", "june"], ["dolores", "gus"]], "the host sends june back")
	_lobby().place_wanted.emit(1)
	_expect(_bout().place == 1, "the host picks another place")
	_lobby().start_wanted.emit(true)


func _build_apart() -> void:
	_expect(_game.build.is_open() and not _lobby().visible, "building starts")
	_expect(_game.versus.clock.left > BuildClock.FIRST - 1.0, "with five minutes on the clock")
	await _until(func() -> bool: return _has(_game.build.plans_now().red), "red builds something")
	await _wait(5)
	_expect(not _has(_game.build.workshop.plan), "the host doesn't see it")
	_expect(_shops().red.pile.wood < Bout.START.wood, "red paid for it")
	_expect(_shops().blue.pile == Bout.START, "and blue didn't")
	await _until(func() -> bool: return _ready_teams().has(Teams.RED), "red pulls the lever")
	_expect(not _game.build.workshop.lever.is_counting(), "nothing starts yet")
	# The friends have to see that first.
	await get_tree().create_timer(1.0).timeout
	_game.build.workshop.lever.wanted.emit(true)
	await _until(func() -> bool: return not _game.build.is_open(), "both are ready, so building ends")
	_expect(_has(_game.run.setup.red_plan), "red rides what red built")


func _ride() -> void:
	var run: CrashRun = _game.run
	await _until(_is_in.bind(CrashRun.Phase.RIDE), "the ride starts")
	_expect(_ground().level.place.title == TeamScreen.place_title(1), "where the host wanted")
	await _until(func() -> bool: return run.red.steer == -1.0, "dolores steers the red cart")
	_expect(run.blue.steer == 0.0, "and only that one")
	_patience = LONGEST_RIDE
	await _until(_is_in.bind(CrashRun.Phase.SCAVENGE), "the crash is over")
	_expect(run.crowd.walkers.size() == 4, "all four are on their feet")
	_expect(_game.versus._fair._delay >= HostClock.BEHIND, "the host's keys count as late as a friend's")
	var wood: int = _shops().red.pile.wood
	run.crowd.bank(Teams.RED, [], FOUND, "")
	_expect(_shops().red.pile.wood == wood + FOUND.wood, "red's bin pays red")
	await _until(_is_in.bind(CrashRun.Phase.RESULT), "the round ends")
	await _until(func() -> bool: return _casts() == [["hank", "june"], ["dolores"]], "gus leaves")
	_expect(_is_in(CrashRun.Phase.RESULT), "which doesn't stop anything")
	await get_tree().create_timer(VersusGame.BREATHER + 1.0).timeout
	await _key(KEY_SPACE)


func _build_with_one_less() -> void:
	await _until(func() -> bool: return _game.build.is_open(), "everyone builds again")
	_expect(_bout().round_number == 2, "for the second round")
	_expect(_game.versus.clock.left <= BuildClock.LATER, "with three minutes")
	_expect(_bout().shares() == {Teams.BLUE: 1, Teams.RED: 2}, "dolores gets twice as much now")
	await get_tree().create_timer(2.0).timeout
	_bout().score.red = 2
	_game.versus.clock.left = 1.0
	await _until(func() -> bool: return not _game.build.is_open(), "building ends when the time is up")
	_patience = LONGEST_RIDE
	_bout().score.red = 1
	_bout().score.blue = 1
	await _until(_is_in.bind(CrashRun.Phase.RESULT), "the second round ends")
	await get_tree().create_timer(VersusGame.BREATHER + 1.0).timeout
	_bout().score.assign({Teams.BLUE: 1, Teams.RED: 2})
	await _key(KEY_SPACE)


func _go_on_later() -> void:
	await _until(func() -> bool: return _casts() == [["hank", "june"], []], "dolores leaves while building")
	await _until(func() -> bool: return _lobby().visible, "so everyone is back in the lobby")
	_expect("blue 1 : 2 red" in _lobby()._go_on.text, "and can go on later")
	await _until(func() -> bool: return _casts() == [["hank"], ["june"]], "june takes the other side")
	_lobby().start_wanted.emit(false)
	await _until(func() -> bool: return _game.build.is_open(), "the same match goes on")
	_expect(_bout().score == {Teams.BLUE: 1, Teams.RED: 2}, "with the same score")


func _party() -> void:
	await get_tree().create_timer(1.0).timeout
	_game.build.finish()
	_game.versus.ride()
	_patience = LONGEST_RIDE
	await _until(_is_in.bind(CrashRun.Phase.RESULT), "another round ends")
	_bout().score.assign({Teams.BLUE: 1, Teams.RED: 3})
	await get_tree().create_timer(VersusGame.BREATHER + 1.0).timeout
	await _key(KEY_SPACE)
	_expect(_game.ceremony.is_on(), "three wins make a party")
	_expect(_game.ceremony._stage.team == Teams.RED, "for the winners")
	await _until(func() -> bool: return _game.ceremony.can_end(), "it can end")
	await get_tree().create_timer(1.0).timeout
	await _key(KEY_SPACE)
	_expect(_lobby().visible and not _game.ceremony.is_on(), "after it everyone is in the lobby")
	await _until(func() -> bool: return _casts()[1] == [], "june leaves")


func _bout() -> Bout:
	return _game.versus.bout


func _lobby() -> TeamScreen:
	return _game.versus.lobby.screen


func _shops() -> Dictionary:
	return _game.duel.shops


func _ready_teams() -> Dictionary:
	return _game.versus.clock.ready_teams


## Who is on blue and on red.
func _casts() -> Array:
	var roster: Roster = _game.online.casting.roster
	return Teams.BOTH.map(func(team: String) -> Array:
		return roster.on_team(team).filter(roster.has_chosen).map(roster.person_of))


func _number(person: String) -> int:
	return _game.online.casting.roster.owner_of(person)


func _has(plan: Array[PlannedPart]) -> bool:
	return PlanTree.find_type(plan, SECRET) >= 0


func _is_in(phase: CrashRun.Phase) -> bool:
	return _game.run.phase == phase
