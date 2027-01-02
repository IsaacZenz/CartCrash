class_name TapePlayer
extends Node3D
## Plays a recording: a run in which everything goes the way it went. It only goes forwards, because what
## happened can't be undone. Starting over means a new TapePlayer.

signal ended

## Poses are unpacked this long (ms) before they are needed, so that there is always one to move towards.
const AHEAD := 400.0

var run: ReplayRun
## Milliseconds since the start.
var clock := 0.0
## 1 is as fast as it went.
var pace := 1.0
## Both computers, or both times, ended with the same result.
var agreed := false

var _tape: Tape
var _movers: Movers
var _poses := PoseHistory.new()
var _replay: Replay
var _next := 0
var _is_over := false


func _init(tape: Tape) -> void:
	# Things have to be in place before anything else looks at them.
	process_physics_priority = -3
	_tape = tape
	var setup := RunCodec.unpack(tape.message.duplicate(true), Duel.new())
	setup.outfits = tape.outfits
	run = ReplayRun.new(setup)
	run.my_seat = tape.about.seat
	if setup.versus:
		run.add_child(Rails.new(run.context.ground))
	_movers = Movers.new(run)
	_replay = Replay.new(run, _movers)
	_replay.agreed.connect(func() -> void: agreed = true)
	_replay.add(tape.happenings.duplicate(true))
	add_child(run)


func _physics_process(delta: float) -> void:
	if _is_over:
		return
	clock = minf(clock + pace * 1000.0 / Engine.physics_ticks_per_second, _tape.about.length)
	var time := _tape.start + clock
	while _next < _tape.packets.size() and PosePacket.time_of(_tape.packets[_next]) <= time + AHEAD:
		var packet := _tape.packets[_next]
		_poses.add(PosePacket.time_of(packet), PosePacket.unpack(packet))
		_next += 1
	_replay.catch_up(time)
	_poses.show(time, _movers, delta)
	if clock >= _tape.about.length:
		_is_over = true
		ended.emit()
