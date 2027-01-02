class_name BoxOffice
extends Node
## Connects the replay theatre with the game: records every run, offers to watch the crash again, and plays what you
## pick in the start menu. See "How replays work" in the code guide.

const OFFER := "T: watch again"

var theatre := Theatre.new()
var recorder: Recorder

var _game: Node
## The crash that just happened. Null when there is nothing to watch.
var _tape: Tape
## Its file, or "" when it has none.
var _path := ""
## The file of what is on now.
var _now_on := ""


## `game` is fight_flow/main.gd.
func _init(game: Node, controls: Controls) -> void:
	_game = game
	recorder = Recorder.new(game.online.show)
	add_child(recorder)
	add_child(theatre)
	recorder.taped.connect(_on_taped)
	controls.replay_pressed.connect(_on_again)
	theatre.closed.connect(_on_closed)
	theatre.star_pressed.connect(_on_star)
	game.door.menu.tapes.picked.connect(_on_picked)
	# A friend's game goes on without waiting, and so does the host when someone comes or goes.
	game.online.run_ready.connect(func(_run: ReplayRun) -> void: theatre.close())
	game.online.casting.changed.connect(theatre.close)


func follow(run: CrashRun) -> void:
	theatre.close()
	_tape = null
	_path = ""
	_game._hud.offer = ""
	recorder.follow(run, _game.duel)


func play(tape: Tape, path: String) -> void:
	_now_on = path
	_game.camera.look.pause(true)
	_game.door.panel.close()
	# Only one of the two worlds is drawn and heard.
	_game.get_viewport().disable_3d = true
	_game._effects.process_mode = Node.PROCESS_MODE_DISABLED
	Teams.mine = tape.about.team
	theatre.open(tape, TapeShelf.is_starred(path))


func _on_taped(tape: Tape) -> void:
	_tape = tape
	_path = TapeShelf.save(tape)
	_game._hud.offer = KeyHints.GAP + OFFER


func _on_again() -> void:
	var is_free: bool = not (_game.build.is_open() or _game.door.is_open() or _game.pause.menu.visible)
	if _tape and is_free and _game.run.phase == CrashRun.Phase.RESULT:
		play(_tape, _path)


func _on_picked(path: String) -> void:
	var tape := TapeShelf.read(path)
	if tape:
		play(tape, path)
	else:
		_game.door.menu.say("That replay is broken, so it can't play.")


func _on_closed() -> void:
	Teams.mine = _game.online.casting.my_team()
	_game.get_viewport().disable_3d = false
	_game._effects.process_mode = Node.PROCESS_MODE_INHERIT
	_game.camera.look.pause(_game.door.is_open())
	_game.door.menu.tapes.refresh()


func _on_star() -> void:
	if not _now_on:
		theatre.tell("This one couldn't be saved, so it can't have a star.")
		return
	var path := TapeShelf.switch_star(_now_on)
	_path = path if _path == _now_on else _path
	_now_on = path
	theatre.show_star(TapeShelf.is_starred(path))
	theatre.tell("It stays, until you take the star off." if TapeShelf.is_starred(path) else "No star any more.")
