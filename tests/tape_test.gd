class_name TapeTest
extends TheatreGoer
## Checks the files of the replay theatre: which ones stay, and what happens to broken or old ones.
## godot --headless --fixed-fps 60 -- --tapes


static func from_command_line(game: Node) -> TapeTest:
	return TapeTest.new(game) if "--tapes" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	_use_shelf("user://test_tapes/")
	await _wait(5)
	_check_shelf()
	_empty_shelf()
	_finish("TAPES")


func _check_shelf() -> void:
	var when := 1000000000.0
	var tape := _make_tape(when)
	var first := TapeShelf.switch_star(TapeShelf.save(tape))
	_expect(TapeShelf.is_starred(first) and TapeShelf.read(first) != null, "a recording with a star can be read")
	for i in TapeShelf.KEPT + 2:
		tape.about.when = when + i + 1.0
		TapeShelf.save(tape)
	var paths := TapeShelf.paths()
	_expect(paths.size() == TapeShelf.KEPT + 1, "the last %d stay" % TapeShelf.KEPT)
	_expect(paths[-1] == first, "and the one with a star, though it is the oldest")
	_expect(TapeShelf.read_about(paths[0]).when == when + TapeShelf.KEPT + 2, "the newest comes first")
	tape.about.when = when + 100.0
	tape.about.game = "0.1.0"
	var old := TapeShelf.save(tape)
	_expect(TapeShelf.read(old) == null, "a recording from another version isn't played")
	_expect("version 0.1.0" in TapeList.describe(TapeShelf.read_about(old)), "and the list says why")
	var whole := FileAccess.get_file_as_bytes(first)
	var file := FileAccess.open(first, FileAccess.WRITE)
	file.store_buffer(whole.slice(0, whole.size() / 2))
	file.close()
	_expect(TapeShelf.read(first) == null, "half a file isn't played either")


func _make_tape(when: float) -> Tape:
	var tape := Tape.new()
	tape.about = {
		game = Tape.version_now(), when = when, title = "Green Valley", result = "They got your Little Guy", length = 1000,
		team = Teams.BLUE, seat = Crew.DRIVER,
	}
	tape.add_happenings([[500, RunEvents.GO]])
	return tape
