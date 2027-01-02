class_name CrewChanges
extends RefCounted
## Someone joined, left, or plays someone else. Whoever joins during a ride gets on at the next
## run, and whoever joins during building can help right away.

var _game: Node
var _hud: Hud
## How many were in a versus match the last time.
var _people := 1


## `game` is fight_flow/main.gd.
func _init(game: Node, hud: Hud) -> void:
	_game = game
	_hud = hud


func update() -> void:
	if _game.online.is_guest():
		if _game.build.is_open():
			_game.build.change_crew(_game.online.casting.roster.cast(Teams.mine))
		_game.versus.lobby.show_now()
		return
	if _game.versus.is_on():
		_tell(_game.online.casting.roster.ids().size() - _people)
		_people = _game.online.casting.roster.ids().size()
		_game.versus.change_crew()
		return
	_people = 1
	var cast: Array[String] = _game.online.casting.roster.cast()
	# There is no run yet when the game starts up and finds who you played last time.
	if not _game.run or _game.run is ReplayRun or cast == _game.duel.cast:
		return
	var change: int = Crew.seats_of(cast).size() - Crew.seats_of(_game.duel.cast).size()
	_tell(change)
	_game.duel.cast = cast
	if _game.build.is_open():
		_game.online.catch_up(_game.run, _game.duel)
		_game.build.change_crew(cast)
	elif _game.run.phase == CrashRun.Phase.READY:
		var is_leaving := SetOff.is_on(_game.run)
		_game.begin_run()
		if is_leaving:
			_game.run.add_child(SetOff.new(_game.run))


## `change` is how many people came in, below 0 when they left.
func _tell(change: int) -> void:
	if change:
		_game.door.panel.close()
		_hud.tell_news("A friend is in!" if change > 0 else "A friend left.")
