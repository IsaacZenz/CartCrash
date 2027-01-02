class_name HostFeed
extends Node
## On the host: sends friends the run, what happens in it, and where everything is.

var _connection: Connection
var _line: GameLine
var _witness: RunWitness
var _run_id := 0
## Friends who have this run.
var _told: Array[int] = []
var _roster: Roster


func _init(connection: Connection, line: GameLine) -> void:
	_connection = connection
	_line = line


func _ready() -> void:
	set_process(false)


func follow(run: CrashRun, duel: Duel, roster: Roster) -> void:
	_run_id = (_run_id + 1) % 256
	_roster = roster
	_witness = RunWitness.new(run, Time.get_ticks_msec)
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
	if not _witness.is_due(delta / Engine.time_scale):
		return
	var friends := _connection.friends()
	var list := _witness.happened()
	if list:
		_line.tell_happenings(friends, list)
	for packet in _witness.poses(_run_id):
		_line.tell_poses(friends, packet)
