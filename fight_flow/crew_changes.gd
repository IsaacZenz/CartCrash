class_name CrewChanges
extends RefCounted
## Someone joined, left, or plays someone else. Whoever joins during a ride gets on at the next
## run, and whoever joins during building can help right away.

var _game: Node
var _hud: Hud


## `game` is fight_flow/main.gd.
func _init(game: Node, hud: Hud) -> void:
	_game = game
	_hud = hud


func update() -> void:
	var cast: Array[String] = _game.online.casting.roster.cast()
	if _game.online.is_guest():
		if _game.build.is_open():
			_game.build.change_crew(cast)
		return
	if _game.versus.is_on():
		_game.versus.change_crew()
		return
	# There is no run yet when the game starts up and finds who you played last time.
	if not _game.run or _game.run is ReplayRun or cast == _game.duel.cast:
		return
	var change: int = Crew.seats_of(cast).size() - Crew.seats_of(_game.duel.cast).size()
	if change:
		_game.door.panel.close()
		_hud.tell_news("A friend is in!" if change > 0 else "A friend left.")
	_game.duel.cast = cast
	if _game.build.is_open():
		_game.online.catch_up(_game.run, _game.duel)
		_game.build.change_crew(cast)
	elif _game.run.phase == CrashRun.Phase.READY:
		var is_leaving := SetOff.is_on(_game.run)
		_game.begin_run()
		if is_leaving:
			_game.run.add_child(SetOff.new(_game.run))
