class_name ComputerCorner
extends Node3D
## The old computer on the hilltop that shows whom you meet next. E sits you down in front of it, and E
## again gets you up. Everyone looks for themselves.

## You look at the screen now, or don't any more.
signal shown(is_shown: bool)

## Close to the lever, so you pass it before you start.
const PLACE := Vector3(5.0, 0, -5.2)
const REACH := 2.3
## The picture stands still when you are farther away than this.
const AWAKE := 9.0
## How far your eyes are from the glass, and how long it takes to sit down.
const EYES := 0.46
const SIT_TIME := 0.35
const FIELD := 52.0

var screen := ComputerScreen.new()

var _builder: Builder
var _model: OldComputer
var _camera := Camera3D.new()
var _noise := AudioStreamPlayer.new()
var _hints := KeyHints.new()
var _words := CanvasLayer.new()
var _is_open := false
## From 0 for standing to 1 for sitting.
var _seated := 0.0


func _init(builder: Builder) -> void:
	_builder = builder
	var here := Workshop.place_z()
	position = PLACE + Vector3.UP * (Hill.height(PLACE.x, here + PLACE.z) - Hill.height(0, here))
	rotation.y = atan2(-PLACE.x, -PLACE.z)
	_model = OldComputer.new(screen.get_texture())
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_camera.near = 0.03
	_camera.top_level = true
	# Your own body would be in the way. It only shows in the mirror.
	_camera.set_cull_mask_value(LookingGlass.LAYER, false)
	for node: Node in [screen, _model, _camera, _noise, _words]:
		add_child(node)


func _ready() -> void:
	var root := Words.layer()
	_words.add_child(root)
	Spots.put(root, _hints, Control.PRESET_CENTER_BOTTOM)
	screen.switch_on(false)


## The cart you meet next. `run` is the one that is waiting behind the workshop.
func show_rival(run: CrashRun) -> void:
	var plan := run.setup.blue_plan if Teams.mine == Teams.RED else run.setup.red_plan
	screen.show_rival(plan, run.setup.trick, run.context)


func is_open() -> bool:
	return _is_open


## What E does here, or "".
func hint() -> String:
	return "E: see who you're up against" if _builder.has_control and _is_close() else ""


## E was pressed. Returns false when you are nowhere near.
func use() -> bool:
	if not _is_open and not _is_close():
		return false
	_switch(not _is_open)
	return true


func _switch(is_open: bool) -> void:
	_is_open = is_open
	screen.switch_on(is_open)
	_hints.say("E: get up" if is_open else "")
	if is_open:
		_play("beep")
		_builder.release_control()
		_camera.make_current()
	else:
		_play("click")
		_builder.take_control()
	shown.emit(is_open)


func _is_close() -> bool:
	return _builder.global_position.distance_to(global_position) < REACH


func _process(delta: float) -> void:
	screen.rest(_builder.global_position.distance_to(global_position) > AWAKE)
	if not _is_open and _seated == 0.0:
		return
	_seated = move_toward(_seated, float(_is_open), delta / SIT_TIME)
	var glass := _model.global_transform * OldComputer.SCREEN
	var seat := Transform3D(global_basis.orthonormalized(), glass + global_basis.z.normalized() * EYES)
	var share := smoothstep(0.0, 1.0, _seated)
	_camera.global_transform = _builder.camera.global_transform.interpolate_with(seat, share)
	_camera.fov = lerpf(Builder.FIELD, FIELD, share)
	if _seated == 0.0:
		_builder.camera.make_current()


## Keys and clicks belong to the computer while you sit there.
func _input(event: InputEvent) -> void:
	var is_key: bool = event is InputEventKey and event.physical_keycode != KEY_F11
	if not _is_open or not event.is_pressed() or not (is_key or event is InputEventMouseButton):
		return
	if event is InputEventMouseButton or event.physical_keycode in [KEY_E, KEY_ESCAPE, KEY_TAB] and not event.is_echo():
		_switch(false)
	get_viewport().set_input_as_handled()


func _play(sound: String) -> void:
	_noise.stream = load("res://sounds/%s.wav" % sound)
	_noise.volume_db = -8.0
	_noise.play()
