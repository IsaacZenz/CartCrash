class_name InviteSlip
extends SignBoard
## Tells someone who hosts how friends get in, until the first one is there.

const CODE := "O: get the code for your friends"
## Easy to end up with by accident, so it says what it means.
const HOME := "O: only your home can join, get a code for others"

var _connection: Connection
var _hint: Control
var _shown := ""


func _init() -> void:
	super(false, 9)
	visible = false


func watch(connection: Connection) -> void:
	_connection = connection


func _process(_delta: float) -> void:
	visible = _connection != null and _connection.is_hosting() and _connection.friends().is_empty()
	var words := HOME if visible and _connection.port else CODE
	if not visible or words == _shown:
		return
	_shown = words
	if _hint:
		_hint.queue_free()
	_hint = KeyHints.make_hint(words)
	add_child(_hint)
