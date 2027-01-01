class_name HostKeys
extends RefCounted
## What the keys do during a run. A friend's keys do nothing here, because the host decides.

## Seconds before a result can be left, so that a last jump doesn't skip it.
const BREATHER := 0.8

var _game: Node


## `game` is fight_flow/main.gd.
func _init(game: Node, controls: Controls) -> void:
	_game = game
	controls.go.connect(_for_host(_go))
	controls.enough.connect(_for_host(_head_back))
	controls.build.connect(_for_host(_build))
	controls.start_over.connect(_for_host(_start_over))
	controls.skip_place.connect(_for_host(_skip_place))
	controls.rival_rule_switched.connect(_for_host(_game.switch_rival_rule))


func _for_host(action: Callable) -> Callable:
	return func() -> void:
		if not _game.online.is_guest():
			action.call()


func _go() -> void:
	var run: CrashRun = _game.run
	if _game.ceremony.is_on():
		if _game.ceremony.can_end():
			_game.open_build()
	elif run.phase == CrashRun.Phase.READY:
		_game.start_ride()
	elif run.phase == CrashRun.Phase.RESULT and run.clock > BREATHER:
		_game.next_run()
		if not _game.ceremony.is_on():
			_game.open_build()


func _build() -> void:
	if _game.run.phase == CrashRun.Phase.READY and not _game.ceremony.is_on():
		_game.open_build()


func _start_over() -> void:
	# Nobody throws away a win over the last boss.
	if _game.ceremony.is_on() or Ceremony.is_earned(_game.run):
		return
	_game.give_up()
	_game.open_build()


func _skip_place() -> void:
	if _game.run.phase == CrashRun.Phase.READY and not _game.door.is_open():
		_game.skip_place()


func _head_back() -> void:
	if _game.run.phase == CrashRun.Phase.SCAVENGE:
		_game.run.scavenge.finish()
