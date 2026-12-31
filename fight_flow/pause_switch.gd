class_name PauseSwitch
extends Node
## Opens the pause menu. Alone, that stops the game. With a friend the game goes on, and only
## your own keys and mouse let go of it.

signal exit_pressed
signal switched(is_open: bool)

var menu := PauseMenu.new()

var _online: Online


func _init(online: Online) -> void:
	_online = online
	# This has to keep working while everything else stands still.
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu)
	menu.resume_pressed.connect(close)
	menu.exit_pressed.connect(func() -> void:
		close()
		exit_pressed.emit())
	# A friend may come or go while the menu is open.
	online.casting.changed.connect(_update)


func open() -> void:
	menu.open()
	_update()
	switched.emit(true)


func close() -> void:
	if menu.visible:
		menu.visible = false
		_update()
		switched.emit(false)


func _update() -> void:
	if not is_inside_tree():
		return
	var is_host_of_friends := not _online.connection.friends().is_empty()
	var is_alone := not _online.is_guest() and not is_host_of_friends
	get_tree().paused = menu.visible and is_alone
	KeyboardPilot.is_resting = menu.visible
	if is_alone:
		menu.say("The game stands still.")
	elif is_host_of_friends:
		menu.say("The game goes on.\nIf you exit, it ends for your friends too.")
	else:
		menu.say("The game goes on without you.")
