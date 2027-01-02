class_name FriendShow
extends Node
## On a friend's computer: shows the host's run, and sends back what you do.

## The host has set up a run and this is a copy of it.
signal run_ready(run: ReplayRun)
signal disagreed(host_says: String, i_say: String)

## A run is over, and this is how many of them ended the same here as on the host's computer.
signal compared(same: int, runs: int)

## What the host said about the run on the screen, for Recorder.
signal run_heard(message: Dictionary)
signal happenings_heard(list: Array)
signal poses_heard(packet: PackedByteArray)

## Times a second that the lean goes out.
const RATE := 30.0

## What you want to do on foot. Filled in by the keyboard.
var feet: FootInput

var _connection: Connection
var _line: GameLine
var _duel: Duel
var _clock := HostClock.new()
var _run_id := -1
var _movers: Movers
var _poses: PoseHistory
var _replay: Replay
var _since := 0.0
var _same := 0
var _runs := 0


func _init(connection: Connection, line: GameLine, duel: Duel) -> void:
	# Things have to be in place before anything else looks at them.
	process_physics_priority = -3
	_connection = connection
	_line = line
	_duel = duel
	line.run_told.connect(_on_run_told)
	line.happenings_told.connect(_on_happenings_told)
	line.poses_told.connect(_on_poses_told)


func _ready() -> void:
	set_physics_process(false)


func stop() -> void:
	_run_id = -1
	_same = 0
	_runs = 0
	set_physics_process(false)


func _on_run_told(message: Dictionary) -> void:
	var run := ReplayRun.new(RunCodec.unpack(message, _duel))
	_run_id = message.id
	_movers = Movers.new(run)
	_poses = PoseHistory.new()
	_replay = Replay.new(run, _movers)
	_replay.disagreed.connect(func(host_says: String, i_say: String) -> void:
		disagreed.emit(host_says, i_say)
		_count(false))
	_replay.agreed.connect(_count.bind(true))
	_clock.start_run()
	set_physics_process(true)
	run_heard.emit(message)
	run_ready.emit(run)


func _count(is_same: bool) -> void:
	_runs += 1
	_same += int(is_same)
	compared.emit(_same, _runs)


func _on_happenings_told(list: Array) -> void:
	if _run_id >= 0:
		_replay.add(list)
		happenings_heard.emit(list)


func _on_poses_told(packet: PackedByteArray) -> void:
	if packet.size() < PosePacket.HEADER or PosePacket.run_of(packet) != _run_id:
		return
	var time := PosePacket.time_of(packet)
	_clock.hear(time)
	_poses.add(time, PosePacket.unpack(packet))
	poses_heard.emit(packet)


func _physics_process(delta: float) -> void:
	var real := delta / Engine.time_scale
	var time := _clock.advance(real)
	_replay.catch_up(time)
	_poses.show(time, _movers, delta)
	_since += real
	if _since > 1.0 / RATE and _connection.is_guest():
		_since = 0.0
		_line.tell_lean(KeyboardPilot.sideways(), KeyboardPilot.is_braking())
		_line.tell_feet(feet)
