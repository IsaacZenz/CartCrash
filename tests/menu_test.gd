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


func follow(_run: CrashRun) -> void:
	pass


func _ready() -> void:
	_check_roster()
	# Lets the game finish starting.
	await get_tree().process_frame
	await _check_menu()
	await _check_going_back()
	print("MENU " + ("%d checks failed" % _failed if _failed else "all good"))
	get_tree().quit(mini(_failed, 1))


func _check_roster() -> void:
	var roster := Roster.new()
	var people := Crew.PLAYABLE.keys()
	_expect(people.size() == 4, "there are four people")
	for id: int in [20, 30, 40]:
		roster.join(id)
	_expect(roster.cast() == people, "four players all get someone else")
	_expect(not roster.pick(20, people[0]), "nobody gets someone who is taken")
	_expect(not roster.pick(20, "nobody"), "or someone who doesn't exist")
	_expect(not roster.pick(50, people[0]), "strangers can't pick")
	roster.leave(40)
	_expect(roster.pick(20, people[3]) and roster.is_free(people[1]), "someone who left is free again")
	_expect(roster.cast() == [people[0], people[3], people[2]], "seats keep the order of joining")


func _check_menu() -> void:
	var door: FrontDoor = _game.door
	_game.go_home()
	_expect(door.menu.visible and not _game.build.is_open(), "the game opens on the start menu")
	await _press(KEY_SPACE, false)
	_expect(_game.run.phase == CrashRun.Phase.READY, "keys don't reach the game behind the menu")
	door.menu.play_pressed.emit()
	_expect(door.picker.visible and not door.menu.visible, "then you choose who to be")
	await _press(KEY_LEFT)
	await _press(KEY_ENTER)
	_expect(not door.is_open() and _game.build.is_open(), "picking someone opens the workshop")
	_expect(_driver() == "dolores", "left from the first is the last, and they drive")
	_expect(_game.build.workshop._builder.has_control, "the mouse looks around again")


func _check_going_back() -> void:
	_game.build.finish()
	await _press(KEY_ESCAPE)
	_expect(_game.door.menu.visible, "Esc goes back to the menu")
	_game.door.menu.play_pressed.emit()
	await _press(KEY_D)
	await _press(KEY_D)
	await _press(KEY_ESCAPE)
	_expect(_game.door.menu.visible and not _game.door.picker.visible, "Esc goes back from choosing")
	_expect(_driver() == "dolores", "without changing who you are")


func _driver() -> String:
	return Crew.cast[0]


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
