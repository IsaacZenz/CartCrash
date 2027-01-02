class_name FrontDoor
extends Node
## The way into a game: the start menu first, and then choosing who to be. Someone who joins
## a friend from inside the game chooses here too.

## You chose which saved game to play, or a new one. This comes before `entered`.
signal game_chosen(slot: SaveSlot, is_new: bool)
## You want to host a versus duel. This also comes before `entered`.
signal versus_chosen
## You have picked someone and want to play.
signal entered
## A menu covers the game, or stopped covering it.
signal switched(is_open: bool)

## Off in tests, so they don't touch what you saved.
var saves := true
var menu := StartMenu.new()
## For playing with a friend from inside the game.
var panel := OnlinePanel.new()
var picker: PersonPicker

var _online: Online
## The person you asked for. The host may still say no.
var _wanted := ""


func _init(online: Online) -> void:
	_online = online
	picker = PersonPicker.new(online.casting)
	for screen: Node in [menu, picker, panel]:
		add_child(screen)
	menu.game_chosen.connect(_on_game_chosen)
	menu.join_pressed.connect(online.join)
	menu.versus_pressed.connect(_on_versus_chosen)
	menu.quit_pressed.connect(func() -> void: get_tree().quit())
	picker.picked.connect(pick)
	picker.back_pressed.connect(_on_back)
	panel.host_pressed.connect(online.host)
	panel.home_pressed.connect(online.meeting.host_at_home)
	panel.join_pressed.connect(online.join)
	panel.leave_pressed.connect(online.leave)
	online.meeting.said.connect(_say)
	online.meeting.invited.connect(picker.invite.offer)
	online.meeting.invited.connect(panel.offer)
	online.joined.connect(_choose)
	online.casting.changed.connect(_on_cast_changed)


func is_open() -> bool:
	return menu.visible or picker.visible


## Shows the start menu, with a line about why you are back there.
func open(news := "") -> void:
	panel.close()
	picker.visible = false
	menu.open()
	menu.say(news)
	switched.emit(true)


func pick(person: String) -> void:
	_wanted = person
	_online.casting.pick(person)


## Shows news about connecting on whichever screen is open.
func _say(words: String) -> void:
	# The box behind O keeps the last news, so you can still read it later.
	panel.say(words)
	if is_open():
		menu.say(words)
		picker.say(words)
	elif words:
		panel.open()


func _choose() -> void:
	panel.close()
	_wanted = ""
	menu.visible = false
	picker.open()
	switched.emit(true)


func _on_game_chosen(slot: SaveSlot, is_new: bool) -> void:
	game_chosen.emit(slot, is_new)
	_online.connection.is_test = TestGame.is_it(slot)
	_choose()
	if slot.kind == SaveSlot.HOSTED:
		_online.host()


func _on_versus_chosen() -> void:
	versus_chosen.emit()
	_online.connection.is_test = false
	_choose()
	_online.host()


## Going back also ends the game with your friends.
func _on_back() -> void:
	var was_guest := _online.is_guest()
	_online.leave()
	# A guest is sent back to the menu by leaving.
	if not was_guest:
		open()


func _on_cast_changed() -> void:
	if not picker.visible or not _wanted or _online.casting.my_person() != _wanted:
		return
	if saves:
		PersonFile.save(_wanted)
	_wanted = ""
	picker.visible = false
	switched.emit(false)
	entered.emit()
