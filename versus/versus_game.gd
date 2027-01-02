class_name VersusGame
extends Node
## Runs a versus match: the lobby, then building, riding and grabbing scrap until a team has won enough
## rounds, then the party. The host decides, and friends are told. Bout remembers, BuildClock ends building.

## Seconds before a result can be left, so that a last jump doesn't skip it.
const BREATHER := 1.5

## Carts that missed each other go again as they are, but not forever: one of them may be too broken to get
## there. After this many misses in a row everyone gets to build again, without pay.
const MISSES := 2

## Only the host's is ever on.
var bout: Bout
var clock: BuildClock
var lobby: VersusLobby

var _game: Node
## Rides in a row in which the carts missed each other.
var _misses := 0
var _fair: FairKeys
## Null until a match. Main has the one of blue.
var _red_earnings: Earnings


## `game` is fight_flow/main.gd.
func _init(game: Node, controls: Controls) -> void:
	_game = game
	bout = Bout.new(game.duel.shops)
	clock = BuildClock.new(game.build, game.online)
	lobby = VersusLobby.new(game, bout)
	controls.go.connect(_on_go)


func _ready() -> void:
	add_child(clock)
	add_child(lobby)
	lobby.start_wanted.connect(start_match)


## Whether the run on the screen is one of these, on the host's computer or a friend's.
func is_on() -> bool:
	return bout.is_on or (_game.run and not _game.run.setup.versus.is_empty())


func start() -> void:
	bout.is_on = true
	bout.start_over()
	lobby.news = ""
	_game.online.casting.play_versus(true)
	_read_casts()
	lobby.tell()


func stop() -> void:
	bout.is_on = false
	bout.is_playing = false
	_game.online.casting.play_versus(false)
	lobby.close()


## Either a new one, or the one that was saved.
func start_match(is_new: bool) -> void:
	if bout.is_playing or not bout.has_both():
		return
	var saved := {} if is_new else MatchFile.read()
	if saved:
		bout.unpack(saved)
	else:
		bout.begin()
	lobby.news = ""
	lobby.tell()
	_open_round()


## The workshops, with the clock running. First comes a run with the carts as they are, so that the
## computer in the workshop shows what the other team's cart looked like.
func _open_round() -> void:
	MatchFile.save(bout)
	_game.begin_run()
	_game.build.open(bout.plans)
	clock.start(BuildClock.FIRST if bout.round_number == 1 else BuildClock.LATER)


func follow(run: CrashRun) -> void:
	_red_earnings = null
	lobby.show_now()
	if _fair:
		_fair.queue_free()
	_fair = null
	if not run.setup.versus:
		return
	run.add_child(Rails.new(run.context.ground))
	run.finished.connect(_on_finished)
	if bout.is_on:
		run.add_child(Marshal.new(run))
		_red_earnings = Earnings.new(run, _game.duel.shops.red, null, Teams.RED)
		var friends: Array[int] = _game.online.casting.roster.friends_on(Teams.RED)
		_fair = FairKeys.new(run.feet[Teams.mine][run.my_seat], _game.online.connection.worst_delay(friends))
		add_child(_fair)
		run.feet[Teams.mine][run.my_seat] = _fair.late


## Someone joined, left, changed sides or plays someone else. During a ride nothing changes until it is over.
func change_crew() -> void:
	_read_casts()
	if not bout.is_playing:
		lobby.news = ""
		lobby.tell()
		if _game.run.phase == CrashRun.Phase.READY:
			_game.begin_run()
	elif _game.ceremony.is_on():
		if bout.has_both():
			_game.begin_run()
		else:
			_back_to_lobby("")
	elif _game.build.is_open():
		if not bout.has_both():
			_pause()
			return
		_game.online.catch_up(_game.run, _game.duel)
		for team: String in Teams.BOTH:
			_game.build.change_team(team, bout.casts[team].duplicate())
		clock.share()
	elif _game.run.phase == CrashRun.Phase.READY:
		_ride_or_pause()


## On the hill with what was built, and off after a moment.
func ride() -> void:
	_game.begin_run()
	_game.run.add_child(SetOff.new(_game.run))


func _ride_or_pause() -> void:
	if bout.has_both():
		ride()
	else:
		_pause()


## Nobody is left on one of the teams. The match waits in its file.
func _pause() -> void:
	if _game.build.is_open():
		bout.plans = _game.build.plans_now().duplicate()
	MatchFile.save(bout)
	_back_to_lobby("The other team is gone. The match is saved, so you can go on with it later.")


func _back_to_lobby(news: String) -> void:
	bout.start_over()
	lobby.news = news
	_game.begin_run()
	lobby.tell()


func _read_casts() -> void:
	for team: String in bout.casts:
		bout.casts[team] = _game.online.casting.roster.cast(team)


func _on_go() -> void:
	if not bout.is_playing or _game.door.is_open():
		return
	if _game.ceremony.is_on():
		if _game.ceremony.can_end():
			_game.ceremony.close()
			_back_to_lobby("")
	elif _game.run.phase == CrashRun.Phase.RESULT and _game.run.clock > BREATHER:
		next_round()


## Counted right away, so that nothing is lost when someone leaves now.
func _on_finished(crashed: bool) -> void:
	_misses = 0 if crashed else _misses + 1
	if not crashed or not bout.is_playing:
		return
	bout.next_round(_game.run)
	if Bout.champion(bout.score):
		MatchFile.clear()
	else:
		MatchFile.save(bout)


func next_round() -> void:
	if Bout.champion(bout.score):
		_game.begin_run()
	elif not bout.has_both():
		_pause()
	elif _misses in range(1, MISSES):
		ride()
	else:
		_misses = 0
		_open_round()
