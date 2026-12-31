class_name HostFeed
extends Node
## On the host: sends friends the run, what happens in it, and where everything is.

## Times a second that poses go out.
const RATE := 30.0
## Things that moved less than this (metres, or about radians) are left out.
const STILL := 0.0005
## Every this many times, everything is sent, in case something got lost.
const FULL_EVERY := 10

var _connection: Connection
var _line: GameLine
var _movers: Movers
var _happenings: Happenings
var _run_id := 0
var _sent := {}
var _since := 0.0
var _count := 0


func _init(connection: Connection, line: GameLine) -> void:
	_connection = connection
	_line = line


func _ready() -> void:
	set_process(false)


func follow(run: CrashRun, duel: Duel) -> void:
	_run_id = (_run_id + 1) % 256
	_movers = Movers.new(run)
	_happenings = Happenings.new(run, _movers)
	_sent.clear()
	_count = 0
	run.passenger_pilot = FriendPilot.new(_line)
	run.feet.passenger = _line.friend_feet
	var message := RunCodec.pack(run.setup, duel)
	message.id = _run_id
	_line.tell_run(_connection.friends(), message)
	set_process(true)


func stop() -> void:
	set_process(false)


## Counted in real time, so slow motion looks just as smooth on the friend's screen.
func _process(delta: float) -> void:
	_since += delta / Engine.time_scale
	if _since < 1.0 / RATE:
		return
	_since = fmod(_since, 1.0 / RATE)
	var friends := _connection.friends()
	var list := _happenings.take()
	if list:
		_line.tell_happenings(friends, list)
	for packet in PosePacket.pack(Time.get_ticks_msec(), _run_id, _changed_poses()):
		_line.tell_poses(friends, packet)


func _changed_poses() -> Dictionary:
	var is_full := _count % FULL_EVERY == 0
	_count += 1
	var changed := {}
	for number in _movers.count():
		var pose := _movers.pose_of(number)
		if is_full or not _sent.has(number) or _has_moved(_sent[number], pose):
			changed[number] = pose
			_sent[number] = pose
	return changed


func _has_moved(before: Transform3D, now: Transform3D) -> bool:
	return (before.origin.distance_to(now.origin) > STILL
		or before.basis.x.distance_to(now.basis.x) > STILL or before.basis.y.distance_to(now.basis.y) > STILL)
