class_name VersusLine
extends Node
## What the computers say to each other about a versus match, besides what every run needs: the lobby, the
## build clock, and what a friend wants.

## News from the host. See VersusGame and BuildClock for what is in it.
signal told(news: Dictionary)
## Someone wants something, such as ["side"]. On the host, also when it is the host.
signal asked(who: int, what: Array)

var _connection: Connection


func _init(connection: Connection) -> void:
	_connection = connection


func tell(news: Dictionary) -> void:
	for id in _connection.friends():
		_hear_news.rpc_id(id, news)


func ask(what: Array) -> void:
	if _connection.is_guest():
		_hear_wish.rpc_id(Roster.HOST, what)
	else:
		asked.emit(Roster.HOST, what)


@rpc("authority", "reliable")
func _hear_news(news: Dictionary) -> void:
	told.emit(news)


@rpc("any_peer", "reliable")
func _hear_wish(what: Array) -> void:
	var id := multiplayer.get_remote_sender_id()
	if id in _connection.friends():
		asked.emit(id, what)
