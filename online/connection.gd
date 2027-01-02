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
## The same for a code. Finding a way between two homes can take a while.
const FAR_PATIENCE := 25.0

## Where a game on the home network listens. 0 is for a game that friends in other homes can join.
var port := 0
## How many friends the host lets in.
var most_friends := MOST_FRIENDS
## The game is a test game, see TestGame. The host sets it, and friends hear it when they come in.
var is_test := false

var _friends: Array[int] = []
var _is_in := false
var _waited := 0.0
var _patience := PATIENCE
var _nobody := ""
var _meter := DelayMeter.new(self)


func _ready() -> void:
	add_child(_meter)
	multiplayer.peer_disconnected.connect(_on_peer_gone)
	multiplayer.connected_to_server.connect(_on_reached_host)
	multiplayer.connection_failed.connect(func() -> void: _give_up(_nobody))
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
	return roundi(_meter.delay)


## The longest delay that any of these friends measured. Only for the host.
func worst_delay(of: Array[int]) -> float:
	return of.reduce(func(worst: float, id: int) -> float: return maxf(worst, _meter.heard.get(id, 0.0)), 0.0)


## What friends in other homes need to join you. "" when you aren't hosting, or only on the home network.
func code() -> String:
	return Lines.code_of(multiplayer.multiplayer_peer) if is_hosting() else ""


## Returns false when this computer won't allow it, usually because a game is already hosted.
func host() -> bool:
	close()
	# One spare place, so that someone who can't stay can be told why.
	var line := Lines.host_home(port, MOST_FRIENDS + 1) if port else Lines.host_far()
	if not line:
		return false
	multiplayer.multiplayer_peer = line
	return true


## Takes a code, or an address on the home network.
func join(address: String) -> bool:
	close()
	var is_far := Lines.is_code(address)
	var line := Lines.join_far(address) if is_far else Lines.join_home(address, USUAL_PORT)
	if not line:
		return false
	_patience = FAR_PATIENCE if is_far else PATIENCE
	_nobody = "Nobody answered. Ask for a new code, because it changes every time your friend hosts." if is_far \
			else "Nobody answered. An address only works in the same home. For other homes, ask for the long code."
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
	if _waited > _patience:
		_give_up(_nobody)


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
	elif _friends.size() >= most_friends:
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
