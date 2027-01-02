class_name Online
extends Node
## Playing with friends. This is the only file here that the rest of the game talks to.

## You are in a friend's game now. The first run may take a while to come.
signal joined
## You joined a friend, and this is what to show now.
signal run_ready(run: ReplayRun)
## You are in a friend's game, and this is the cart being built.
signal build_told(plan: Array[PlannedPart], shop: Dictionary)
## A friend in your game wants to change the cart. See Blueprint.
signal edit_asked(friend: int, edit: Array)
## You are in a friend's game, and the host couldn't do what you asked.
signal edit_refused(why: String)
## A friend pulls the start lever, or wants everyone to wait.
signal lever_asked(person: String, is_go: bool)
## You are in a friend's game, and the host says that the countdown starts or stops.
signal lever_told(is_go: bool, person: String)
## A friend in a versus duel wants the next one of ReadyCarts.
signal cart_asked(team: String)
## A friend presses a number key at the control panel.
signal fire_asked(team: String, seat: String, number: int)
## You were in a friend's game, and that is over.
signal went_home(reason: String)

var connection := Connection.new()
## Hosting, joining, and the news about it.
var meeting := Meeting.new(connection)
var show: FriendShow
## Who plays which person.
var casting: Casting
## What everyone wears.
var outfits: OutfitLine
var ladder: LadderLine
var builders: BuildersLine
var _line := GameLine.new()
var _feed: HostFeed
var _is_in := false


func _init(duel: Duel) -> void:
	name = "Online"
	connection.name = "Connection"
	_line.name = "Line"
	show = FriendShow.new(connection, _line, duel)
	_feed = HostFeed.new(connection, _line)
	for node: Node in [connection, _line, show, _feed]:
		add_child(node)
	_line.build_told.connect(func(rows: Array, shop: Dictionary) -> void:
		build_told.emit(PlannedPart.from_rows(rows), shop))
	_line.edit_refused.connect(func(why: String) -> void: edit_refused.emit(why))
	_line.lever_asked.connect(_on_lever_asked)
	_line.lever_told.connect(func(is_go: bool, person: String) -> void: lever_told.emit(is_go, person))
	_line.edit_asked.connect(_on_edit_asked)
	_line.fire_asked.connect(_on_fire_asked)
	_line.cart_asked.connect(_on_cart_asked)
	connection.friend_left.connect(_on_friend_left)
	# After the line above, because a change starts a new run for whoever is left.
	casting = Casting.new(connection, _line)
	outfits = OutfitLine.new(connection, casting)
	outfits.name = "Outfits"
	add_child(outfits)
	ladder = LadderLine.new(connection)
	ladder.name = "Ladder"
	add_child(ladder)
	builders = BuildersLine.new(connection, casting.roster)
	builders.name = "Builders"
	add_child(builders)
	casting.changed.connect(builders.update)
	connection.joined.connect(_on_joined)
	connection.lost.connect(_on_lost)
	show.run_ready.connect(func(run: ReplayRun) -> void: run_ready.emit(run))


## True while someone else's computer runs the game.
func is_guest() -> bool:
	return connection.is_guest()


func host() -> void:
	meeting.host()


func join(address: String) -> void:
	meeting.join(address)


## Shows a run to whoever has joined.
func share(run: CrashRun, duel: Duel) -> void:
	if connection.friends().is_empty():
		_feed.stop()
	else:
		_feed.follow(run, duel, casting.roster)


## For someone who joins while the others are building: they get the last run, to have something behind
## the workshop. The others aren't disturbed.
func catch_up(run: CrashRun, duel: Duel) -> void:
	if _feed.is_processing():
		_feed.catch_up(run, duel)
	else:
		share(run, duel)


## Shows the cart being built to whoever has joined.
func share_build(plan: Array[PlannedPart], shop: Shop) -> void:
	_line.tell_build(connection.friends(), PlannedPart.to_rows(plan), shop.pack())


## Asks the host for a change to the cart.
func ask_edit(edit: Array) -> void:
	_line.ask_edit(edit)


## Tells a friend why the cart didn't change. "" says nothing.
func refuse_edit(friend: int, why: String) -> void:
	if why:
		_line.tell_refused(friend, why)


func ask_lever(is_go: bool) -> void:
	_line.ask_lever(is_go)


## Tells whoever has joined that someone started the countdown, or stopped it.
func share_lever(is_go: bool, person: String) -> void:
	_line.tell_lever(connection.friends(), is_go, person)


## Asks the host to fire something from the control panel.
func ask_fire(number: int) -> void:
	_line.ask_fire(number)


## Asks the host for another cart in a versus duel.
func ask_cart() -> void:
	_line.ask_cart()


func leave() -> void:
	var was_guest := is_guest()
	meeting.leave()
	show.stop()
	_feed.stop()
	_is_in = false
	casting.be_alone()
	if was_guest:
		went_home.emit("You left.")


func _on_edit_asked(friend: int, edit: Array) -> void:
	if friend in connection.friends() and not GearTrade.is_for_someone_else(edit, casting.roster.person_of(friend)):
		edit_asked.emit(friend, edit)


func _on_fire_asked(friend: int, number: int) -> void:
	if friend in connection.friends():
		fire_asked.emit(casting.roster.team_of(friend), casting.roster.seat_of(friend), number)


func _on_cart_asked(friend: int) -> void:
	if friend in connection.friends():
		cart_asked.emit(casting.roster.team_of(friend))


func _on_lever_asked(friend: int, is_go: bool) -> void:
	if friend in connection.friends():
		lever_asked.emit(casting.roster.person_of(friend), is_go)


func _on_joined() -> void:
	_is_in = true
	TestGame.visit(connection.is_test)
	joined.emit()


func _on_friend_left(id: int) -> void:
	_line.forget(id)
	if connection.friends().is_empty():
		_feed.stop()


func _on_lost(reason: String) -> void:
	var was_in := _is_in
	show.stop()
	_is_in = false
	casting.be_alone()
	if was_in:
		went_home.emit(reason)
	else:
		meeting.said.emit(reason)
