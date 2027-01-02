class_name VersusGame
extends Node
## Connects a versus duel to the rest of the game: who is in, who is ready, and what the keys do. The
## host decides, and a friend's computer is told.

## Seconds before a result can be left, so that a last jump doesn't skip it.
const BREATHER := 1.5

## Only the host's is ever on.
var bout := Bout.new()
## Who pressed Space for this round, by person.
var ready_people: Array[String] = []

var _game: Node
var _hud: Hud


## `game` is fight_flow/main.gd.
func _init(game: Node, controls: Controls, hud: Hud) -> void:
	_game = game
	_hud = hud
	controls.go.connect(_on_go)
	controls.build.connect(_on_choose)


func _ready() -> void:
	_game.online.cart_asked.connect(_choose_for)
	_game.online.lever_asked.connect(_on_ready_asked)
	_game.online.lever_told.connect(func(_is_go: bool, person: String) -> void: _note(person))


## Whether the run on the screen is one of these, on the host's computer or a friend's.
func is_on() -> bool:
	return bout.is_on or (_game.run and not _game.run.setup.versus.is_empty())


func start() -> void:
	bout.start()
	_game.online.casting.roster.is_versus = true
	_game.online.connection.most_friends = 1
	_read_casts()


func stop() -> void:
	bout.is_on = false
	_game.online.casting.roster.is_versus = false
	_game.online.connection.most_friends = Connection.MOST_FRIENDS


func follow(run: CrashRun) -> void:
	ready_people.clear()
	if not run.setup.versus:
		return
	run.add_child(Rails.new())
	if bout.is_on:
		run.add_child(Marshal.new(run))


## Someone joined, left, or plays someone else. During a ride nothing changes until it is over.
func change_crew() -> void:
	var before: Array[String] = bout.casts[Teams.RED]
	_read_casts()
	var now: Array[String] = bout.casts[Teams.RED]
	if before.is_empty() != now.is_empty():
		_game.door.panel.close()
		bout.start_over()
		_hud.tell_news("Your friend left." if now.is_empty() else "Your friend is in!")
	if _game.run.phase == CrashRun.Phase.READY:
		_game.begin_run()


func _read_casts() -> void:
	for team: String in bout.casts:
		bout.casts[team] = _game.online.casting.roster.cast(team)


func _on_go() -> void:
	if not is_on() or _game.door.is_open():
		return
	var run: CrashRun = _game.run
	if run.phase == CrashRun.Phase.READY and VersusWords.has_friend(run):
		if _game.online.is_guest():
			_game.online.ask_lever(true)
		else:
			_on_ready_asked(_game.online.casting.my_person(), true)
	elif bout.is_on and run.phase == CrashRun.Phase.RESULT and run.clock > BREATHER:
		next_round()


func next_round() -> void:
	# Whoever came or went during the ride already started the count over.
	if _game.run.setup.casts == bout.casts:
		bout.next_round(_game.run)
	_game.begin_run()


func _on_choose() -> void:
	if not is_on() or _game.door.is_open() or _game.run.phase != CrashRun.Phase.READY:
		return
	if _game.online.is_guest():
		_game.online.ask_cart()
	else:
		_choose_for(Teams.mine)


## On the host. Whoever was ready has to look again, because this may change their mind.
func _choose_for(team: String) -> void:
	if bout.is_on and bout.can_choose() and _game.run.phase == CrashRun.Phase.READY:
		bout.choose_next(team)
		_game.begin_run()


## On the host: someone pressed Space. With both it starts.
func _on_ready_asked(person: String, _is_go: bool) -> void:
	if not bout.is_on or _game.run.phase != CrashRun.Phase.READY or person in ready_people:
		return
	_note(person)
	_game.online.share_lever(true, person)
	if ready_people.size() == Teams.BOTH.size():
		_game.start_ride()


func _note(person: String) -> void:
	if is_on():
		ready_people.append(person)
		_hud.show_versus(ready_people)
