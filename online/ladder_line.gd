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
var _pusher: LadderPusher
## The host's are the real ones, and friends have a copy.
var _holder := NOBODY
var _place := RollingLadder.PARKED
var _since := 0.0
## You rolled it since its place last went out.
var _has_moved := false


func _init(connection: Connection) -> void:
	_connection = connection
	connection.friend_left.connect(func(id: int) -> void: _on_hold_asked(id, false, _place))


## A workshop has opened, for the host or for a friend. Its ladder is parked.
func follow(workshop: Workshop) -> void:
	_pusher = workshop.ladder
	_holder = NOBODY
	_place = RollingLadder.PARKED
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
	_place = place
	_has_moved = true


func _process(delta: float) -> void:
	_since += delta
	if not _has_moved or _since < 1.0 / RATE:
		return
	_since = 0.0
	_has_moved = false
	if _connection.is_guest():
		_hear_place.rpc_id(Roster.HOST, _place)
	else:
		_pass_on(Roster.HOST)


## On the host.
func _on_hold_asked(who: int, wants: bool, place: Vector3) -> void:
	if wants and _holder == NOBODY:
		_holder = who
	elif not wants and _holder == who:
		_holder = NOBODY
		if RollingLadder.makes_sense(place):
			_place = place
	elif not wants:
		return
	# Also when someone else was first, so that whoever asked hears about it.
	for id in _connection.friends():
		_hear_news.rpc_id(id, _place, _holder)
	_show(Roster.HOST)


func _pass_on(from: int) -> void:
	for id in _connection.friends():
		if id != from:
			_hear_place.rpc_id(id, _place)


func _show(me: int, is_first := false) -> void:
	if is_instance_valid(_pusher):
		_pusher.hear(_place, _holder == me, _holder != NOBODY, is_first)


## A friend's workshop has opened, maybe long after the host's.
@rpc("any_peer", "reliable", "call_remote", 3)
func _hear_hello() -> void:
	var id := multiplayer.get_remote_sender_id()
	if id in _connection.friends():
		_hear_news.rpc_id(id, _place, _holder, true)


@rpc("any_peer", "reliable", "call_remote", 3)
func _hear_hold(wants: bool, place: Vector3) -> void:
	var id := multiplayer.get_remote_sender_id()
	if id in _connection.friends():
		_on_hold_asked(id, wants, place)


@rpc("authority", "reliable", "call_remote", 3)
func _hear_news(place: Vector3, holder: int, is_first := false) -> void:
	_holder = holder
	if holder != multiplayer.get_unique_id():
		_place = place
	_show(multiplayer.get_unique_id(), is_first)


## Only from whoever holds it, by way of the host.
@rpc("any_peer", "reliable", "call_remote", 3)
func _hear_place(place: Vector3) -> void:
	var from := multiplayer.get_remote_sender_id()
	if not RollingLadder.makes_sense(place):
		return
	if _connection.is_guest():
		if from != Roster.HOST or _holder in [NOBODY, multiplayer.get_unique_id()]:
			return
	elif from != _holder:
		return
	_place = place
	_show(multiplayer.get_unique_id())
	if not _connection.is_guest():
		_pass_on(from)
