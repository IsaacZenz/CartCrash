class_name Recorder
extends Node
## Records every run, also when you play alone. On the host it watches the run itself. On a friend's computer it
## keeps what the host says.

## A crash is over, and this is all of it.
signal taped(tape: Tape)

var _tape: Tape
## Null on a friend's computer.
var _witness: RunWitness
## What the host said about the run that comes next.
var _heard := {}
## Milliseconds of play. It stands still in a pause, and goes on at the same speed in slow motion.
var _clock := 0.0


func _init(show: FriendShow) -> void:
	# Before anything happens in the same tick.
	process_physics_priority = -10
	show.run_heard.connect(func(message: Dictionary) -> void: _heard = message)
	show.happenings_heard.connect(func(list: Array) -> void: _tape.add_happenings(list))
	show.poses_heard.connect(func(packet: PackedByteArray) -> void: _tape.add_poses(packet))


func _ready() -> void:
	set_process(false)


func follow(run: CrashRun, duel: Duel) -> void:
	_tape = Tape.new()
	_witness = null
	set_process(false)
	if run is ReplayRun:
		_tape.message = _heard
	else:
		_witness = RunWitness.new(run, _now)
		# A copy, because the shop and the crew change while the run goes on.
		_tape.message = RunCodec.pack(run.setup, duel).duplicate(true)
	run.started.connect(_on_started.bind(run))
	run.finished.connect(_on_finished.bind(run, duel))


func _now() -> int:
	return roundi(_clock + Engine.get_physics_interpolation_fraction() * 1000.0 / Engine.physics_ticks_per_second)


func _physics_process(_delta: float) -> void:
	_clock += 1000.0 / Engine.physics_ticks_per_second


func _process(delta: float) -> void:
	if _witness.is_due(delta / Engine.time_scale):
		_look()


func _look() -> void:
	_tape.add_happenings(_witness.happened())
	for packet in _witness.poses():
		_tape.add_poses(packet)


func _on_started(run: CrashRun) -> void:
	for team: String in run.context.crew.casts:
		for person: String in run.context.crew.casts[team]:
			_tape.outfits[person] = Outfits.of(person).duplicate()
	set_process(_witness != null)


func _on_finished(crashed: bool, run: CrashRun, duel: Duel) -> void:
	set_process(false)
	if _witness:
		_look()
	# A friend who came in halfway has no start.
	if not crashed or _tape.start < 0:
		return
	var words := _words(run, duel)
	_tape.about = {
		game = Tape.version_now(), when = Time.get_unix_time_from_system(), title = words[0], result = words[1],
		length = int(_tape.happenings[-1][0]) - _tape.start, team = Teams.mine, seat = run.my_seat,
	}
	taped.emit(_tape)


## Where it was, and how it ended.
func _words(run: CrashRun, duel: Duel) -> Array[String]:
	if run.setup.versus:
		var other := VersusWords.name_of(run, Teams.other(Teams.mine))
		return ["Versus %s, round %d" % [other, run.setup.versus.round], VersusWords.headline(run)]
	var level := duel.level()
	return ["%s, %s" % [level.title(), level.round_words().to_lower()], ResultText.headline(run).get_slice(" + ", 0)]
