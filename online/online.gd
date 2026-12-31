class_name Online
extends Node
## Playing with a friend. This is the only file here that the rest of the game talks to.

## Someone sat down in your cart, or got out of it.
signal crew_changed(size: int)
## You joined a friend, and this is what to show now.
signal run_ready(run: ReplayRun)
## You are in a friend's game, and this is the cart being built.
signal build_told(plan: Array[PlannedPart], shop: Dictionary, customer: int)
## A friend in your game wants to change the cart. See Blueprint.
signal edit_asked(edit: Array)
## A friend steps up to the stand, or away from it.
signal counter_asked(friend: int, wants_in: bool)
## A friend presses a number key at the control panel.
signal fire_asked(number: int)
## You are back in your own game.
signal went_home(reason: String)
## News about connecting, for the player.
signal said(words: String)

var connection := Connection.new()
var show: FriendShow
var _line := GameLine.new()
var _feed: HostFeed


func _init(duel: Duel) -> void:
	name = "Online"
	connection.name = "Connection"
	_line.name = "Line"
	show = FriendShow.new(connection, _line, duel)
	_feed = HostFeed.new(connection, _line)
	for node: Node in [connection, _line, show, _feed]:
		add_child(node)
	_line.build_told.connect(func(rows: Array, shop: Dictionary, customer: int) -> void:
		build_told.emit(PlannedPart.from_rows(rows), shop, customer))
	_line.counter_asked.connect(_on_counter_asked)
	_line.edit_asked.connect(_on_edit_asked)
	_line.fire_asked.connect(_on_fire_asked)
	connection.friend_joined.connect(_on_friend_joined)
	connection.friend_left.connect(_on_friend_left)
	connection.joined.connect(func() -> void: said.emit("You're in! You ride along from the next run."))
	connection.lost.connect(_on_lost)
	show.run_ready.connect(func(run: ReplayRun) -> void: run_ready.emit(run))


## True while someone else's computer runs the game.
func is_guest() -> bool:
	return connection.is_guest()


func host() -> void:
	if connection.is_hosting() or connection.host():
		var addresses := HomeAddress.list()
		if addresses:
			said.emit("Waiting for a friend. They type: " + "  or  ".join(addresses))
		else:
			said.emit("Waiting for a friend, but this computer doesn't seem to be on a home network.")
	else:
		said.emit("Could not start. Is another game already hosting on this computer?")


func join(address: String) -> void:
	if is_guest() or connection.friends():
		said.emit("You are already playing together.")
	elif connection.join(address):
		said.emit("Looking for %s..." % address)
	else:
		said.emit("That doesn't look like an address.")


## Shows a run to whoever has joined.
func share(run: CrashRun, duel: Duel) -> void:
	if connection.friends().is_empty():
		_feed.stop()
	else:
		_feed.follow(run, duel)


## Shows the cart being built to whoever has joined.
func share_build(plan: Array[PlannedPart], shop: Shop, customer: int) -> void:
	_line.tell_build(connection.friends(), PlannedPart.to_rows(plan), shop.pack(), customer)


## Asks the host for a change to the cart.
func ask_edit(edit: Array) -> void:
	_line.ask_edit(edit)


func ask_counter(wants_in: bool) -> void:
	_line.ask_counter(wants_in)


## Asks the host to fire something from the control panel.
func ask_fire(number: int) -> void:
	_line.ask_fire(number)


func leave() -> void:
	var was_guest := is_guest()
	var had_friend := not connection.friends().is_empty()
	connection.close()
	show.stop()
	_feed.stop()
	if was_guest:
		went_home.emit("You left.")
	elif had_friend:
		crew_changed.emit(1)


func _on_edit_asked(friend: int, edit: Array) -> void:
	if friend in connection.friends():
		edit_asked.emit(edit)


func _on_fire_asked(friend: int, number: int) -> void:
	if friend in connection.friends():
		fire_asked.emit(number)


func _on_counter_asked(friend: int, wants_in: bool) -> void:
	if friend in connection.friends():
		counter_asked.emit(friend, wants_in)


func _on_friend_joined(_id: int) -> void:
	crew_changed.emit(2)


func _on_friend_left() -> void:
	# Or they would keep walking the way they last went.
	_line.friend_feet.move = Vector3.ZERO
	_feed.stop()
	crew_changed.emit(1)


func _on_lost(reason: String) -> void:
	show.stop()
	went_home.emit(reason)
