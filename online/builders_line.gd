class_name BuildersLine
extends Node
## Lets everyone who is building see each other, and what each one holds. Everybody says it about
## themselves, and the host passes it on. Where people are may get lost, because the next news makes up
## for it. What they hold always arrives.

## Times a second that where you are goes out.
const RATE := 20.0
const MOST_PARTS := Blueprint.MOST_PARTS + 10

var _connection: Connection
var _roster: Roster
var _workshop: Workshop
## On the host: what each one holds, as rows, for friends who come in later.
var _loads := {}
var _last_load: Array
var _since := 0.0


func _init(connection: Connection, roster: Roster) -> void:
	_connection = connection
	_roster = roster


## A workshop has opened, for the host or for a friend. Everyone's hands are empty.
func follow(workshop: Workshop) -> void:
	_workshop = workshop
	_last_load = workshop.fellows.my_load()
	_loads.clear()
	if _connection.is_guest():
		_hear_hello.rpc_id(Roster.HOST)


## Someone joined, left or plays someone else.
func update() -> void:
	var ids := _roster.ids()
	for who: int in _loads.keys():
		if who not in ids:
			_loads.erase(who)
	if is_instance_valid(_workshop):
		_workshop.fellows.keep_only(ids)


func _process(delta: float) -> void:
	if not is_instance_valid(_workshop) or not (_connection.is_guest() or _connection.friends()):
		return
	var now := _workshop.fellows.my_load()
	if not is_same(now, _last_load):
		_last_load = now
		_send_load(PlannedPart.to_rows(now))
	_since += delta
	if _since < 1.0 / RATE:
		return
	_since = fmod(_since, 1.0 / RATE)
	var pose := _workshop.fellows.my_pose().pack()
	if _connection.is_guest():
		_hear_pose.rpc_id(Roster.HOST, Roster.HOST, pose)
	else:
		_pass_pose(Roster.HOST, pose)


func _send_load(rows: Array) -> void:
	if _connection.is_guest():
		_hear_load.rpc_id(Roster.HOST, Roster.HOST, Squeeze.pack(rows))
	else:
		_pass_load(Roster.HOST, rows)


## The other friends who build the same cart.
func _mates_of(who: int) -> Array[int]:
	return _roster.friends_on(_roster.team_of(who))


## Whether this computer builds the same cart as they do.
func _is_with_me(who: int) -> bool:
	return _connection.is_guest() or _roster.team_of(who) == Teams.mine


func _pass_pose(who: int, pose: Array) -> void:
	for id in _mates_of(who):
		if id != who:
			_hear_pose.rpc_id(id, who, pose)


func _pass_load(who: int, rows: Array) -> void:
	_loads[who] = rows
	for id in _mates_of(who):
		if id != who:
			_hear_load.rpc_id(id, who, Squeeze.pack(rows))


## Who this is about: whoever sent it, or on a friend's computer whoever the host says. 0 when it
## doesn't count.
func _about(who: int) -> int:
	var from := multiplayer.get_remote_sender_id()
	if not is_instance_valid(_workshop):
		return 0
	if _connection.is_guest():
		return who if from == Roster.HOST else 0
	return from if from in _connection.friends() else 0


## A friend's workshop has opened, maybe long after the host's.
@rpc("any_peer", "reliable", "call_remote", 4)
func _hear_hello() -> void:
	var id := multiplayer.get_remote_sender_id()
	if _about(id):
		for who: int in _loads:
			if who != id and _roster.team_of(who) == _roster.team_of(id):
				_hear_load.rpc_id(id, who, Squeeze.pack(_loads[who]))


@rpc("any_peer", "unreliable_ordered", "call_remote", 5)
func _hear_pose(who: int, packed: Array) -> void:
	who = _about(who)
	var pose := BuilderPose.unpack(packed)
	if not who or not pose:
		return
	if _is_with_me(who):
		_workshop.fellows.show_pose(who, _roster.seat_of(who), pose)
	if not _connection.is_guest():
		_pass_pose(who, packed)


@rpc("any_peer", "reliable", "call_remote", 4)
func _hear_load(who: int, packed: PackedByteArray) -> void:
	who = _about(who)
	var rows: Variant = Squeeze.unpack(packed)
	if not who or not PlannedPart.are_rows(rows) or rows.size() > MOST_PARTS:
		return
	var parts := PlannedPart.from_rows(rows)
	if not parts.all(func(part: PlannedPart) -> bool: return PartLibrary.has(part.type) and part.place().is_finite()):
		return
	if _is_with_me(who):
		_workshop.fellows.show_load(who, parts)
	if not _connection.is_guest():
		_pass_load(who, rows)
