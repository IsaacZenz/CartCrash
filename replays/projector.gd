class_name Projector
extends SubViewport
## The picture in the replay theatre: a hill, a recorded run on it, and a camera. It has a world of its own, so
## the game behind it notices nothing.

signal ended

var rig := CameraRig.new()
var player: TapePlayer
var is_paused := false
var pace := 1.0

var _tape: Tape
## Everything that stands still during a pause. The camera doesn't.
var _stage := Node3D.new()
var _surroundings := Surroundings.new()
var _effects := CrashEffects.new()
var _little_guys: Array[LittleGuyView] = []


func _init(tape: Tape) -> void:
	_tape = tape
	own_world_3d = true
	msaa_3d = ProjectSettings.get_setting("rendering/anti_aliasing/quality/msaa_3d")
	add_child(_stage)
	_stage.add_child(_surroundings)
	add_child(rig)
	_little_guys = [LittleGuyView.new(rig.look, true), LittleGuyView.new(rig.look, false)]


func _ready() -> void:
	# It needs its sounds first, and only then a run to look at.
	rewind()


## The ways to look at it, by name.
func views() -> Dictionary:
	return {
		"the crash": null, "your Little Guy": _little_guys[0], "their Little Guy": _little_guys[1],
		"free": FreeView.new(rig.look),
	}


## From the start. What broke can't be put back, so it is a new copy of the run.
func rewind() -> void:
	if player:
		_stage.remove_child(player)
		player.queue_free()
	player = TapePlayer.new(_tape)
	player.pace = pace
	player.ended.connect(func() -> void: ended.emit())
	_surroundings.refresh(player.run.context)
	_stage.add_child(player)
	if not _effects.is_inside_tree():
		_stage.add_child(_effects)
	_effects.follow(player.run)
	rig.follow(player.run)
	for view in _little_guys:
		view.follow(player.run)
	player.run.started.connect(rig.snap)
	pause(false)


func pause(is_still: bool) -> void:
	is_paused = is_still
	_stage.process_mode = Node.PROCESS_MODE_DISABLED if is_still else Node.PROCESS_MODE_INHERIT


func set_pace(now: float) -> void:
	pace = now
	player.pace = now
	_effects.set_pace(now)
