class_name LadderLine
extends Node
## Lets everyone who is building see the rolling ladder in the same place. The host decides who
## holds it. Whoever does says where it goes. Playing alone, you are the host.
## Everything here always arrives, in order, on a channel of its own. Poses may get lost, but on a busy
## line that made the ladder jump, and these few messages don't hold up anything else.

const NOBODY := 0
## Times a second that the ladder's place goes out while it moves.
const RATE := 20.0

var _connection: Connection
var _roster: Roster
var _pusher: LadderPusher
## Who holds the ladder of each team, and where it is. The host's are the real ones, and friends have a copy
## of their own team's.
var _holders := {}
var _places := {}
var _since := 0.0
## You rolled it since its place last went out.
var _has_moved := false


func _init(connection: Connection, roster: Roster) -> void:
	_connection = connection
	_roster = roster
	_park()
	connection.friend_left.connect(_on_friend_left)


func _park() -> void:
	for team: String in Teams.BOTH:
		_holders[team] = NOBODY
		_places[team] = RollingLadder.PARKED


## Connection tells this before the roster forgets them, or after. Either way their ladder is free again.
func _on_friend_left(id: int) -> void:
	for team: String in Teams.BOTH:
		if _holders[team] == id:
			_let_go(team, _places[team])


## A workshop has opened, for the host or for a friend. Its ladder is parked.
func follow(workshop: Workshop) -> void:
	_pusher = workshop.ladder
	_park()
	_has_moved = false
	_pusher.hold_wanted.connect(_on_hold_wanted)
	_pusher.rolled.connect(_on_rolled)
	if _connection.is_guest():
		_hear_hello.rpc_id(Roster.HOST)


func _on_hold_wanted(wants: bool, place: Vector3) -> void:
	_has_moved = false
	if _connection.is_guest():
		_hear_hold.rpc_id(Roster.HOST, wants, place)
	else:
		_on_hold_asked(Roster.HOST, wants, place)


func _on_rolled(place: Vector3) -> void:
	_places[Teams.mine] = place
	_has_moved = true


func _process(delta: float) -> void:
	_since += delta
	if not _has_moved or _since < 1.0 / RATE:
		return
	_since = 0.0
	_has_moved = false
	if _connection.is_guest():
		_hear_place.rpc_id(Roster.HOST, _places[Teams.mine])
	else:
		_pass_on(Roster.HOST)


## On the host.
func _on_hold_asked(who: int, wants: bool, place: Vector3) -> void:
	var team := _roster.team_of(who)
	if wants and _holders[team] == NOBODY:
		_holders[team] = who
	elif not wants and _holders[team] == who:
		_let_go(team, place if RollingLadder.makes_sense(place) else _places[team])
		return
	elif not wants:
		return
	# Also when someone else was first, so that whoever asked hears about it.
	_tell(team)


func _let_go(team: String, place: Vector3) -> void:
	_holders[team] = NOBODY
	_places[team] = place
	_tell(team)


func _tell(team: String) -> void:
	for id in _roster.friends_on(team):
		if id in _connection.friends():
			_hear_news.rpc_id(id, _places[team], _holders[team])
	if team == Teams.mine:
		_show(Roster.HOST)


func _pass_on(from: int) -> void:
	var team := _roster.team_of(from)
	for id in _roster.friends_on(team):
		if id != from:
			_hear_place.rpc_id(id, _places[team])


func _show(me: int, is_first := false) -> void:
	if is_instance_valid(_pusher):
		var holder: int = _holders[Teams.mine]
		_pusher.hear(_places[Teams.mine], holder == me, holder != NOBODY, is_first)


## A friend's workshop has opened, maybe long after the host's.
@rpc("any_peer", "reliable", "call_remote", 3)
func _hear_hello() -> void:
	var id := multiplayer.get_remote_sender_id()
	if id in _connection.friends():
		_hear_news.rpc_id(id, _places[_roster.team_of(id)], _holders[_roster.team_of(id)], true)


@rpc("any_peer", "reliable", "call_remote", 3)
func _hear_hold(wants: bool, place: Vector3) -> void:
	var id := multiplayer.get_remote_sender_id()
	if id in _connection.friends():
		_on_hold_asked(id, wants, place)


@rpc("authority", "reliable", "call_remote", 3)
func _hear_news(place: Vector3, holder: int, is_first := false) -> void:
	_holders[Teams.mine] = holder
	if holder != multiplayer.get_unique_id():
		_places[Teams.mine] = place
	_show(multiplayer.get_unique_id(), is_first)


## Only from whoever holds it, by way of the host.
@rpc("any_peer", "reliable", "call_remote", 3)
func _hear_place(place: Vector3) -> void:
	var from := multiplayer.get_remote_sender_id()
	if not RollingLadder.makes_sense(place):
		return
	if _connection.is_guest():
		if from != Roster.HOST or _holders[Teams.mine] in [NOBODY, multiplayer.get_unique_id()]:
			return
		_places[Teams.mine] = place
		_show(multiplayer.get_unique_id())
		return
	var team := _roster.team_of(from)
	if team == "" or from != _holders[team]:
		return
	_places[team] = place
	if team == Teams.mine:
		_show(Roster.HOST)
	_pass_on(from)
