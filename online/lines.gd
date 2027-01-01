class_name Lines
## The two ways that computers reach each other.
## Far: between homes, through the add-on in addons/godot_iroh. The host gets a code, and friends need nothing else.
## Home: on one home network, without internet. Friends type the host's address.

const HOST := LineLibrary.MAIN_CLASS
const FRIEND := &"IrohClient"
const CODE_LENGTH := 43


## False when the add-on is missing and the copy inside the game doesn't work either.
static func can_go_far() -> bool:
	return LineLibrary.is_ready()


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


## Finds the code in a whole message, or in one that was broken into lines. "" when there is none.
static func find_code(text: String) -> String:
	var alone := RegEx.create_from_string("(?<![A-Za-z0-9_-])[A-Za-z0-9_-]{%d}(?![A-Za-z0-9_-])" % CODE_LENGTH)
	var found := alone.search(text)
	if found:
		return found.get_string()
	var joined := "".join(text.split(" ", false)).replace("\n", "").replace("\r", "").replace("\t", "")
	return joined if is_code(joined) else ""


## Something like 192.168.1.20 or 192.168.1.20:24567.
static func is_address(text: String) -> bool:
	var pieces := text.split(":")
	var has_port := pieces.size() == 2
	return pieces[0].is_valid_ip_address() and (pieces.size() == 1 or has_port and pieces[1].is_valid_int())


## For when it is neither a code nor an address.
static func what_is_wrong(text: String) -> String:
	if " " not in text and text.length() > CODE_LENGTH / 2:
		return "That code isn't right: it has %d characters instead of %d. Copy it again." % [text.length(), CODE_LENGTH]
	return "That isn't a code. Your friend can copy it with O, \"Copy the code for your friends\"."


## What friends need to join this line, or "" when it isn't a far one.
static func code_of(line: MultiplayerPeer) -> String:
	return line.call(&"connection_string") if line and line.is_class(HOST) else ""
