class_name GameLine
extends Node
## Everything the computers say to each other during a game. The host sends runs,
## happenings and poses. A friend only sends which way they lean.

## A new run is being set up. See RunCodec.
signal run_told(run: Dictionary)
## Things that happened, in order. Each is [host's time, name, details...]. See Happenings.
signal happenings_told(list: Array)
## Where everything is at one moment. See PosePacket.
signal poses_told(packet: PackedByteArray)

## The cart being built, as rows. See PlannedPart.
signal build_told(rows: Array)
## A friend wants to change the cart. See Blueprint.
signal edit_asked(friend: int, edit: Array)

## The friend's last lean, from -1 to 1. Only the host uses it.
var friend_lean := 0.0


func tell_run(to: Array[int], run: Dictionary) -> void:
	for id in to:
		_hear_run.rpc_id(id, run)


func tell_happenings(to: Array[int], list: Array) -> void:
	for id in to:
		_hear_happenings.rpc_id(id, list)


func tell_poses(to: Array[int], packet: PackedByteArray) -> void:
	for id in to:
		_hear_poses.rpc_id(id, packet)


func tell_lean(lean: float) -> void:
	_hear_lean.rpc_id(1, lean)


func tell_build(to: Array[int], rows: Array) -> void:
	for id in to:
		_hear_build.rpc_id(id, rows)


func ask_edit(edit: Array) -> void:
	_hear_edit.rpc_id(1, edit)


@rpc("authority", "reliable")
func _hear_build(rows: Array) -> void:
	build_told.emit(rows)


@rpc("any_peer", "reliable")
func _hear_edit(edit: Array) -> void:
	edit_asked.emit(multiplayer.get_remote_sender_id(), edit)


@rpc("authority", "reliable")
func _hear_run(run: Dictionary) -> void:
	run_told.emit(run)


@rpc("authority", "reliable")
func _hear_happenings(list: Array) -> void:
	happenings_told.emit(list)


## Poses may get lost on the way. The next ones make up for it. They have their own
## channel, so a lost happening doesn't hold them up.
@rpc("authority", "unreliable_ordered", "call_remote", 1)
func _hear_poses(packet: PackedByteArray) -> void:
	poses_told.emit(packet)


@rpc("any_peer", "unreliable_ordered", "call_remote", 2)
func _hear_lean(lean: float) -> void:
	if is_finite(lean):
		friend_lean = clampf(lean, -1.0, 1.0)
