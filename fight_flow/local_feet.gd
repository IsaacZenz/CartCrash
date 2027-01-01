class_name LocalFeet
extends Node
## Turns your keyboard and mouse into what you want to do on foot.

var input := FootInput.new()

var _camera: CameraRig
var _run: CrashRun


func _init(camera: CameraRig) -> void:
	_camera = camera


func follow(run: CrashRun) -> void:
	_run = run
	input.move = Vector3.ZERO


func _physics_process(_delta: float) -> void:
	if _run.phase != CrashRun.Phase.SCAVENGE or not _camera.look.is_on():
		input.move = Vector3.ZERO
		return
	input.yaw = _camera.foot.yaw()
	var ahead := float(_held(KEY_S, KEY_DOWN)) - float(_held(KEY_W, KEY_UP))
	input.move = Vector3(KeyboardPilot.sideways(), 0, ahead).limit_length(1.0).rotated(Vector3.UP, input.yaw)


func _unhandled_input(event: InputEvent) -> void:
	if _run.phase != CrashRun.Phase.SCAVENGE or not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey and event.physical_keycode == KEY_SPACE:
		input.jumps += 1
	elif event is InputEventKey and event.physical_keycode == KEY_F:
		input.gadgets += 1
	elif event is InputEventMouseButton and _camera.look.is_on():
		if event.button_index == MOUSE_BUTTON_LEFT:
			input.uses += 1
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			input.grabs += 1


func _held(key: Key, other: Key) -> bool:
	return Input.is_physical_key_pressed(key) or Input.is_physical_key_pressed(other)
