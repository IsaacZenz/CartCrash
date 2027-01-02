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
## Friends who have this run.
var _told: Array[int] = []
var _roster: Roster
var _sent := {}
var _since := 0.0
var _count := 0


func _init(connection: Connection, line: GameLine) -> void:
	_connection = connection
	_line = line


func _ready() -> void:
	set_process(false)


func follow(run: CrashRun, duel: Duel, roster: Roster) -> void:
	_run_id = (_run_id + 1) % 256
	_roster = roster
	_movers = Movers.new(run)
	_happenings = Happenings.new(run, _movers)
	_sent.clear()
	_count = 0
	var seats := {Teams.BLUE: {}, Teams.RED: {}}
	for friend in _connection.friends():
		seats[roster.team_of(friend)][roster.seat_of(friend)] = friend
		run.feet[roster.team_of(friend)][roster.seat_of(friend)] = _line.feet_of(friend)
	if run.my_seat != Crew.DRIVER:
		# A friend has the wheel, so your keys do what they do in your seat.
		run.pilots.blue = KeyboardPilot.new(run.my_seat)
	for team: String in seats:
		run.helpers[team] = FriendPilot.new(_line, seats[team])
	_told.clear()
	set_process(true)
	catch_up(run, duel)


## Shows the run to whoever hasn't seen it yet.
func catch_up(run: CrashRun, duel: Duel) -> void:
	var message := RunCodec.pack(run.setup, duel)
	message.id = _run_id
	var newcomers := _connection.friends().filter(func(id: int) -> bool: return id not in _told)
	for team: String in Teams.BOTH:
		message.shop = duel.shops[team].pack()
		_line.tell_run(newcomers.filter(func(id: int) -> bool: return _roster.team_of(id) == team), message)
	_told.append_array(newcomers)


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
