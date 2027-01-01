class_name Lines
## The two ways that computers reach each other.
## Far: between homes, through the add-on in addons/godot_iroh. The host gets a code, and friends need nothing else.
## Home: on one home network, without internet. Friends type the host's address.

const HOST := &"IrohServer"
const FRIEND := &"IrohClient"
const CODE_LENGTH := 43


## False when the add-on's file isn't next to the game.
static func can_go_far() -> bool:
	return ClassDB.class_exists(HOST)


## Returns null when it doesn't work.
static func host_far() -> MultiplayerPeer:
	return ClassDB.class_call_static(HOST, &"start") if can_go_far() else null


static func host_home(port: int, most_friends: int) -> MultiplayerPeer:
	var line := ENetMultiplayerPeer.new()
	return line if line.create_server(port, most_friends) == OK else null


static func join_far(code: String) -> MultiplayerPeer:
	return ClassDB.class_call_static(FRIEND, &"network_connect", code) if can_go_far() else null


## `address` may end in a port, like 192.168.1.20:24567.
static func join_home(address: String, usual_port: int) -> MultiplayerPeer:
	var pieces := address.split(":")
	var line := ENetMultiplayerPeer.new()
	var port := int(pieces[1]) if pieces.size() == 2 else usual_port
	return line if line.create_client(pieces[0], port) == OK else null


static func is_code(text: String) -> bool:
	return text.length() == CODE_LENGTH and RegEx.create_from_string("^[A-Za-z0-9_-]+$").search(text) != null


## What friends need to join this line, or "" when it isn't a far one.
static func code_of(line: MultiplayerPeer) -> String:
	return line.call(&"connection_string") if line and line.is_class(HOST) else ""
