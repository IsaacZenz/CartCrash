class_name DelayMeter
extends Node
## Measures how long a word to the host and back takes. Only a friend's computer asks.

const EVERY := 1.0
## How much one answer counts. The rest is what came before, because single answers jump around.
const WEIGHT := 0.3

## In milliseconds, 0 as long as nothing came back.
var delay := 0.0
## On the host: what each friend measured, by their number.
var heard := {}

var _connection: Connection


func _init(connection: Connection) -> void:
	_connection = connection
	name = "Delay"


func _ready() -> void:
	var timer := Timer.new()
	timer.timeout.connect(_ask)
	timer.ignore_time_scale = true
	add_child(timer)
	timer.start(EVERY)


func _ask() -> void:
	if _connection.is_guest():
		_hear_question.rpc_id(Roster.HOST, Time.get_ticks_msec(), delay)
	else:
		delay = 0.0


@rpc("any_peer", "unreliable", "call_remote", 6)
func _hear_question(asked_at: int, last: float) -> void:
	heard[multiplayer.get_remote_sender_id()] = last if is_finite(last) else 0.0
	_hear_answer.rpc_id(multiplayer.get_remote_sender_id(), asked_at)


@rpc("authority", "unreliable", "call_remote", 6)
func _hear_answer(asked_at: int) -> void:
	var took := float(Time.get_ticks_msec() - asked_at)
	delay = lerpf(delay, took, WEIGHT) if delay else took
