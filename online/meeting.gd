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


## Gives you a code for friends anywhere. Also when you were only hosting for your home network.
func host() -> void:
	if _connection.is_hosting() and _connection.port and not _connection.friends():
		_connection.close()
		_connection.port = 0
	if not _connection.is_hosting() and not _connection.host():
		if _connection.port:
			said.emit("Could not start. Is another game already hosting on this computer?")
		else:
			host_at_home("Codes don't work on this computer. Maybe a virus scanner blocked godot_iroh.dll. ")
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
	invited.emit("")
	if _connection.host():
		said.emit(why + HomeAddress.invitation())
	else:
		said.emit(why + "Could not start. Is another game already hosting on this computer?")


## Takes a code, with or without other words around it, or an address on the home network.
func join(text: String) -> void:
	var code := Lines.find_code(text)
	var is_code := code != ""
	var address := code if is_code else text.strip_edges()
	if _connection.is_guest() or _connection.friends():
		said.emit("You are already playing together.")
	elif is_code and address == _connection.code():
		said.emit("That is your own code. Send it to your friends.")
	elif is_code and not Lines.can_go_far():
		said.emit("Codes don't work on this computer. Maybe a virus scanner blocked godot_iroh.dll.")
	elif not is_code and not Lines.is_address(address):
		said.emit(Lines.what_is_wrong(address))
	elif _connection.join(address):
		invited.emit("")
		said.emit("Looking for your friend's game..." if is_code else "Looking for %s..." % address)
	else:
		said.emit("This computer can't start looking for that game.")


func leave() -> void:
	said.emit("")
	_connection.close()
	_connection.port = 0
	invited.emit("")
