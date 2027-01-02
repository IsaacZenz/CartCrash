class_name GameLine
extends Node
## Everything the computers say to each other during a game. The host sends runs,
## happenings and poses. A friend sends what they do and what they
## want to build.

## A new run is being set up. See RunCodec.
signal run_told(run: Dictionary)
## Things that happened, in order. Each is [host's time, name, details...]. See Happenings.
signal happenings_told(list: Array)
## Where everything is at one moment. See PosePacket.
signal poses_told(packet: PackedByteArray)

## The cart being built, as rows, and what the team owns. See PlannedPart and Shop.
signal build_told(rows: Array, shop: Dictionary)
## The start lever. See LeverCorner.
signal lever_asked(friend: int, is_go: bool)
signal lever_told(is_go: bool, person: String)
## A friend wants to change the cart. See Blueprint.
signal edit_asked(friend: int, edit: Array)
## The host couldn't do your change.
signal edit_refused(why: String)
## A friend wants another cart in a versus duel. See Bout.
signal cart_asked(friend: int)
## A friend presses a number key at the control panel.
signal fire_asked(friend: int, number: int)
## Who plays which person now. See Roster.
signal roster_told(picks: Dictionary)
signal person_asked(friend: int, person: String)

## Each friend's last lean, from -1 to 1. Only the host uses it.
var _leans := {}
## Who holds the brake. Only the host uses it.
var _brakes := {}
## What each friend wants to do on foot. Only the host uses it.
var _feet := {}


func lean_of(friend: int) -> float:
	return _leans.get(friend, 0.0)


func is_braking(friend: int) -> bool:
	return _brakes.get(friend, false)


func feet_of(friend: int) -> FootInput:
	if not _feet.has(friend):
		_feet[friend] = FootInput.new()
	return _feet[friend]


## A friend left. Without this they would keep walking the way they last went.
func forget(friend: int) -> void:
	feet_of(friend).move = Vector3.ZERO
	_feet.erase(friend)
	_leans.erase(friend)
	_brakes.erase(friend)


func tell_run(to: Array[int], run: Dictionary) -> void:
	for id in to:
		_hear_run.rpc_id(id, Squeeze.pack(run))


func tell_happenings(to: Array[int], list: Array) -> void:
	for id in to:
		_hear_happenings.rpc_id(id, list)


func tell_poses(to: Array[int], packet: PackedByteArray) -> void:
	for id in to:
		_hear_poses.rpc_id(id, packet)


## The driver's A and D arrive as a lean too.
func tell_lean(lean: float, is_held: bool) -> void:
	_hear_lean.rpc_id(1, lean, is_held)


func tell_feet(feet: FootInput) -> void:
	_hear_feet.rpc_id(1, feet.pack())


func tell_build(to: Array[int], rows: Array, shop: Dictionary) -> void:
	for id in to:
		_hear_build.rpc_id(id, Squeeze.pack([rows, shop]))


func ask_edit(edit: Array) -> void:
	_hear_edit.rpc_id(1, edit)


func tell_refused(friend: int, why: String) -> void:
	_hear_refused.rpc_id(friend, why)


func ask_lever(is_go: bool) -> void:
	_hear_lever_asked.rpc_id(1, is_go)


func tell_lever(to: Array[int], is_go: bool, person: String) -> void:
	for id in to:
		_hear_lever.rpc_id(id, is_go, person)


func ask_cart() -> void:
	_hear_cart.rpc_id(1)


@rpc("any_peer", "reliable")
func _hear_cart() -> void:
	cart_asked.emit(multiplayer.get_remote_sender_id())


func ask_fire(number: int) -> void:
	_hear_fire.rpc_id(1, number)


@rpc("any_peer", "reliable")
func _hear_fire(number: int) -> void:
	fire_asked.emit(multiplayer.get_remote_sender_id(), number)


func tell_roster(to: Array[int], picks: Dictionary) -> void:
	for id in to:
		_hear_roster.rpc_id(id, picks)


func ask_person(person: String) -> void:
	_hear_person.rpc_id(1, person)


@rpc("authority", "reliable")
func _hear_roster(picks: Dictionary) -> void:
	roster_told.emit(picks)


@rpc("any_peer", "reliable")
func _hear_person(person: String) -> void:
	person_asked.emit(multiplayer.get_remote_sender_id(), person)


@rpc("authority", "reliable")
func _hear_refused(why: String) -> void:
	edit_refused.emit(why)


@rpc("any_peer", "reliable")
func _hear_lever_asked(is_go: bool) -> void:
	lever_asked.emit(multiplayer.get_remote_sender_id(), is_go)


@rpc("authority", "reliable")
func _hear_lever(is_go: bool, person: String) -> void:
	lever_told.emit(is_go, person)


@rpc("authority", "reliable")
func _hear_build(packed: PackedByteArray) -> void:
	build_told.emit.callv(Squeeze.unpack(packed))


@rpc("any_peer", "reliable")
func _hear_edit(edit: Array) -> void:
	edit_asked.emit(multiplayer.get_remote_sender_id(), edit)


@rpc("authority", "reliable")
func _hear_run(packed: PackedByteArray) -> void:
	run_told.emit(Squeeze.unpack(packed))


@rpc("authority", "reliable")
func _hear_happenings(list: Array) -> void:
	happenings_told.emit(list)


## Poses may get lost on the way. The next ones make up for it. They have their own
## channel, so a lost happening doesn't hold them up.
@rpc("authority", "unreliable_ordered", "call_remote", 1)
func _hear_poses(packet: PackedByteArray) -> void:
	poses_told.emit(packet)


@rpc("any_peer", "unreliable_ordered", "call_remote", 2)
func _hear_lean(lean: float, is_held: bool) -> void:
	_brakes[multiplayer.get_remote_sender_id()] = is_held
	if is_finite(lean):
		_leans[multiplayer.get_remote_sender_id()] = clampf(lean, -1.0, 1.0)


@rpc("any_peer", "unreliable_ordered", "call_remote", 2)
func _hear_feet(packed: Array) -> void:
	feet_of(multiplayer.get_remote_sender_id()).unpack(packed)
