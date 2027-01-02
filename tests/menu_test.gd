class_name MenuTest
extends Node
## Checks the way into a game: the start menu, choosing who to be, and going back. Also the
## rules for who gets whom, with more players than can join today.
## godot --headless --fixed-fps 60 -- --menu

var _game: Node
var _failed := 0


static func from_command_line(game: Node) -> MenuTest:
	return MenuTest.new(game) if "--menu" in OS.get_cmdline_user_args() else null


func _init(game: Node) -> void:
	_game = game
	# It has to go on while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS


func follow(_run: CrashRun) -> void:
	pass


func _ready() -> void:
	SaveSlot.folder = "user://test_saves/menu/"
	_check_roster()
	_check_codes()
	# Lets the game finish starting.
	await get_tree().process_frame
	await _check_menu()
	await _check_pause()
	await _check_going_back()
	await _check_hosting()
	print("MENU " + ("%d checks failed" % _failed if _failed else "all good"))
	get_tree().quit(mini(_failed, 1))


func _check_roster() -> void:
	var roster := Roster.new()
	var people := Crew.PLAYABLE.keys()
	_expect(people.size() == 6, "there are six people")
	for id: int in [20, 30, 40]:
		roster.join(id)
	_expect(roster.cast() == people.slice(0, 4), "four players all get someone else")
	_expect(not roster.pick(20, people[0]), "nobody gets someone who is taken")
	_expect(not roster.pick(20, "nobody"), "or someone who doesn't exist")
	_expect(not roster.pick(50, people[0]), "strangers can't pick")
	roster.leave(40)
	_expect(roster.pick(20, people[3]) and roster.is_free(people[1]), "someone who left is free again")
	_expect(roster.cast() == [people[0], people[3], people[2]], "seats keep the order of joining")


func _check_codes() -> void:
	var code := "aB3-_".repeat(8) + "xyz"
	for text: String in [code, " %s\n" % code, "here it is:\n%s\nhurry up!" % code, code.insert(20, "\n"), "`%s`" % code]:
		_expect(Lines.find_code(text) == code, "the code is found in: " + text.c_escape())
	for text: String in [code.left(40), code + "z", "192.168.1.20", "see you at eight", ""]:
		_expect(Lines.find_code(text) == "", "no code in: " + text)
	_expect(Lines.is_address("192.168.1.20") and Lines.is_address("127.0.0.1:24567"), "addresses still work")
	for text: String in [code.left(40), "hank", "192.168.1", "1.2.3.4:x"]:
		_expect(not Lines.is_address(text), "no address: " + text)
	_expect("40 characters" in Lines.what_is_wrong(code.left(40)), "half a code says so")


func _check_hosting() -> void:
	var door: FrontDoor = _game.door
	var line: Connection = _game.online.connection
	door.menu.join_pressed.emit("hank")
	_expect("isn't a code" in door.menu._news.text and not line.is_processing(), "nonsense is refused at once")
	_game.online.meeting.host_at_home()
	_expect(line.is_hosting() and line.code() == "", "you can host for your home only")
	_expect("Only for friends in your home" in door.panel._news.text, "and it says so")
	_game.online.host()
	_expect(line.code().length() == Lines.CODE_LENGTH, "Host a game then still gives a code")
	_expect(door.panel._invite.visible and not door.panel._home.visible, "with a button to copy it")
	_game.open_build()
	await _wait(3)
	var slip: InviteSlip = _game.build.workshop.invite
	_expect(slip.visible and slip._shown == InviteSlip.CODE, "the workshop says where the code is")
	_game.online.leave()
	await _wait(3)
	_expect(not slip.visible and door.panel._host.visible, "until you stop hosting")


func _check_menu() -> void:
	var door: FrontDoor = _game.door
	_game.go_home()
	_expect(door.menu.visible and not _game.build.is_open(), "the game opens on the start menu")
	await _press(KEY_SPACE, false)
	_expect(_game.run.phase == CrashRun.Phase.READY, "keys don't reach the game behind the menu")
	door.menu.game_chosen.emit(SaveSlot.new(SaveSlot.SOLO), true)
	_expect(door.picker.visible and not door.menu.visible, "then you choose who to be")
	await _press(KEY_LEFT)
	await _press(KEY_ENTER)
	_expect(not door.is_open() and _game.build.is_open(), "picking someone opens the workshop")
	_expect(_driver() == "mabel", "left from the first is the last, and they drive")
	_expect(_game.build.workshop._builder.has_control, "the mouse looks around again")


func _check_pause() -> void:
	var builder: Builder = _game.build.workshop._builder
	await _press(KEY_ESCAPE)
	_expect(_is_paused() and _game.pause.menu.visible, "Esc in the workshop pauses")
	_expect(not builder.has_control, "and frees the mouse")
	await _press(KEY_ESCAPE)
	_expect(not _is_paused() and builder.has_control, "Esc again goes on building")
	_game.build.finish()
	_game.start_ride()
	await _wait(20)
	await _press(KEY_ESCAPE)
	var clock: float = _game.run.clock
	var place: Vector3 = _game.run.blue.global_position
	await _press(KEY_R)
	await _wait(20)
	_expect(_game.run.clock == clock and _game.run.blue.global_position == place, "a ride stands still")
	await _press(KEY_ENTER)
	await _wait(20)
	_expect(not _game.pause.menu.visible and _game.run.clock > clock, "Enter goes on with it")
	_expect(_game.run.blue.global_position != place, "and the cart rolls again")
	_game.open_build()


func _is_paused() -> bool:
	return get_tree().paused


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _check_going_back() -> void:
	await _press(KEY_ESCAPE)
	_game.pause.menu.exit_pressed.emit()
	_expect(_game.door.menu.visible and not _is_paused(), "you can exit to the start menu")
	_expect(not _game.build.is_open(), "and the workshop is closed")
	_game.door.menu.game_chosen.emit(SaveSlot.new(SaveSlot.SOLO), true)
	await _press(KEY_D)
	await _press(KEY_D)
	await _press(KEY_ESCAPE)
	_expect(_game.door.menu.visible and not _game.door.picker.visible, "Esc goes back from choosing")
	_expect(_driver() == "mabel", "without changing who you are")


func _driver() -> String:
	return _game.run.context.crew.cast[0]


## Presses and lets go of a key, like a person would.
func _press(key: Key, with_focus := true) -> void:
	if not with_focus:
		get_viewport().gui_release_focus()
	for is_down: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.keycode = key
		event.pressed = is_down
		Input.parse_input_event(event)
		await get_tree().process_frame
		await get_tree().process_frame


func _expect(is_right: bool, what: String) -> void:
	if not is_right:
		_failed += 1
		print("FAILED ", what)
