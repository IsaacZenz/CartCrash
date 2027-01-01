class_name Connection
extends Node
## Opens and closes the line between computers, and checks both run the same version.
## Nothing here knows about carts. What is said over the line is in GameLine.

signal friend_joined(id: int)
signal friend_left(id: int)
## You are in someone else's game now.
signal joined
## Joining failed, or the game you were in has ended.
signal lost(reason: String)

const USUAL_PORT := 24567
const MOST_FRIENDS := 3
## Seconds before giving up on an address that doesn't answer.
const PATIENCE := 8.0

## Where a hosted game listens. Only tests change it.
var port := USUAL_PORT
## The game is a test game, see TestGame. The host sets it, and friends hear it when they come in.
var is_test := false

var _friends: Array[int] = []
var _is_in := false
var _waited := 0.0


func _ready() -> void:
	multiplayer.peer_disconnected.connect(_on_peer_gone)
	multiplayer.connected_to_server.connect(_on_reached_host)
	multiplayer.connection_failed.connect(func() -> void: _give_up("Nobody answered at that address."))
	multiplayer.server_disconnected.connect(func() -> void: _give_up("The host left."))
	set_process(false)


func is_hosting() -> bool:
	return _is_open() and multiplayer.is_server()


## True from the moment you are let into someone's game.
func is_guest() -> bool:
	return _is_in


func friends() -> Array[int]:
	return _friends


## How long a word to the host and back takes, in milliseconds. Only for a friend.
func delay() -> int:
	var line := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	return roundi(line.get_peer(Roster.HOST).get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)) if line else 0


## Returns false when this computer won't allow it, usually because a game is already hosted.
func host() -> bool:
	close()
	var line := ENetMultiplayerPeer.new()
	# One spare place, so that someone who can't stay can be told why.
	if line.create_server(port, MOST_FRIENDS + 1) != OK:
		return false
	multiplayer.multiplayer_peer = line
	return true


## `address` may end in a port, like 192.168.1.20:24567.
func join(address: String) -> bool:
	close()
	var line := ENetMultiplayerPeer.new()
	var pieces := address.split(":")
	var to_port := int(pieces[1]) if pieces.size() == 2 else USUAL_PORT
	if line.create_client(pieces[0], to_port) != OK:
		return false
	multiplayer.multiplayer_peer = line
	_waited = 0.0
	set_process(true)
	return true


func close() -> void:
	set_process(false)
	_is_in = false
	_friends.clear()
	if _is_open():
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null


func _is_open() -> bool:
	return multiplayer.multiplayer_peer is not OfflineMultiplayerPeer and multiplayer.has_multiplayer_peer()


func _exit_tree() -> void:
	close()


func _process(delta: float) -> void:
	_waited += delta / Engine.time_scale
	if _waited > PATIENCE:
		_give_up("Nobody answered at that address.")


func _give_up(reason: String) -> void:
	close()
	lost.emit(reason)


func _on_reached_host() -> void:
	_knock.rpc_id(1, _version())


func _on_peer_gone(id: int) -> void:
	if id in _friends:
		_friends.erase(id)
		friend_left.emit(id)


## The friend asks to come in.
@rpc("any_peer", "reliable")
func _knock(version: String) -> void:
	if not multiplayer.is_server():
		return
	var id := multiplayer.get_remote_sender_id()
	if id in _friends:
		return
	if version != _version():
		_turn_away.rpc_id(id, "The host has version %s and you have %s. Use the same one." % [_version(), version])
	elif _friends.size() >= MOST_FRIENDS:
		_turn_away.rpc_id(id, "That game is full.")
	else:
		_friends.append(id)
		_let_in.rpc_id(id, is_test)
		friend_joined.emit(id)


@rpc("authority", "reliable")
func _let_in(to_test: bool) -> void:
	set_process(false)
	is_test = to_test
	_is_in = true
	joined.emit()


@rpc("authority", "reliable")
func _turn_away(reason: String) -> void:
	_give_up.call_deferred(reason)


func _version() -> String:
	return ProjectSettings.get_setting("application/config/version")
