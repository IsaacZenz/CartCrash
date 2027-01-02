class_name EventTest
extends PretendPlayer
## Checks that a friend's computer can repeat everything the host may send it.
## godot --headless --fixed-fps 60 -- --events

const WRITERS: Array[String] = ["res://online/happenings.gd", "res://online/foot_happenings.gd"]

var _run: CrashRun


## Remembers the errors that Godot reports.
class ErrorCatcher extends Logger:
	var errors: Array[String] = []

	# Godot decides what this takes.
	# gdlint: disable=function-arguments-number
	func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		errors.append(code + rationale)


static func from_command_line(game: Node) -> EventTest:
	return EventTest.new(game) if "--events" in OS.get_cmdline_user_args() else null


func follow(run: CrashRun) -> void:
	_run = run


func _ready() -> void:
	await _wait(5)
	var copy := ReplayRun.new(_run.setup)
	var replay := Replay.new(copy, Movers.new(copy))
	_check_names(replay)
	_check_writers()
	_check_unknown(copy, replay)
	copy.free()
	_finish("EVENTS")


func _check_names(replay: Replay) -> void:
	var events := RunEvents.all()
	_expect(events.size() > 0, "%d events are listed" % events.size())
	for event: String in events:
		_expect(events.count(event) == 1, "\"%s\" is listed once" % event)
		_expect(replay._doers.has(event), "and a friend's computer can repeat it")
	for event: String in replay._doers:
		_expect(event in events, "\"%s\" can be repeated, so it is listed" % event)


## A name in quotes would get around the list, and so around this test.
func _check_writers() -> void:
	var quoted := RegEx.create_from_string("_note(\\.call)?\\(\\s*\"")
	for path in WRITERS:
		_expect(not quoted.search(FileAccess.get_file_as_string(path)), path.get_file() + " only uses names from the list")


func _check_unknown(copy: ReplayRun, replay: Replay) -> void:
	var pecks: Array[Vector3] = []
	copy.coop.pecked.connect(func(at: Vector3) -> void: pecks.append(at))
	var catcher := ErrorCatcher.new()
	OS.add_logger(catcher)
	replay.add([[0, "no_such_event", 1], [0, RunEvents.PECK, Vector3.ONE]])
	replay.catch_up(1.0)
	OS.remove_logger(catcher)
	var is_named := catcher.errors.size() == 1 and "no_such_event" in catcher.errors[0]
	_expect(is_named, "an unknown event is an error with its name")
	_expect(pecks == [Vector3.ONE], "and what comes after it still happens")
