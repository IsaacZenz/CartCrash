class_name Meeting
extends RefCounted
## Starting a game for friends, and going to a friend's. Tells the player how it goes.

## Friends in other homes can join with this code. "" when they can't any more.
signal invited(code: String)
## News about connecting, for the player.
signal said(words: String)

var _connection: Connection


func _init(connection: Connection) -> void:
	_connection = connection


func host() -> void:
	if not _connection.is_hosting() and not _connection.host():
		if _connection.port:
			said.emit("Could not start. Is another game already hosting on this computer?")
		else:
			host_at_home("This computer can't reach other homes. Is godot_iroh.dll next to the game? ")
		return
	var code := _connection.code()
	invited.emit(code)
	said.emit("Waiting for friends. Send them the code." if code else HomeAddress.invitation())


## Without internet: only for friends on the same home network, who type an address.
func host_at_home(why := "") -> void:
	if _connection.is_guest() or _connection.friends():
		said.emit("You are already playing together. Stop that first.")
		return
	_connection.close()
	_connection.port = Connection.USUAL_PORT
	host()
	if why and _connection.is_hosting():
		said.emit(why + HomeAddress.invitation())


## Takes a code, or an address on the home network.
func join(address: String) -> void:
	var is_code := Lines.is_code(address)
	if _connection.is_guest() or _connection.friends():
		said.emit("You are already playing together.")
	elif is_code and address == _connection.code():
		said.emit("That is your own code. Send it to your friends.")
	elif is_code and not Lines.can_go_far():
		said.emit("Codes don't work here, because godot_iroh.dll isn't next to the game.")
	elif _connection.join(address):
		invited.emit("")
		said.emit("Looking for your friend's game..." if is_code else "Looking for %s..." % address)
	else:
		said.emit("That doesn't look like a code or an address.")


func leave() -> void:
	_connection.close()
	_connection.port = 0
	invited.emit("")
