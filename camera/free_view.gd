class_name FreeView
extends CameraView
## Flies wherever you want, also while the replay stands still. The mouse turns it, W A S D moves it, and E and Q
## take it up and down.

## Metres a second.
const SPEED := 7.0
const FAST := 4.0
const LOWEST := deg_to_rad(-85.0)
const HIGHEST := deg_to_rad(85.0)
const GLIDE := 10.0

var _look: MouseLook
var _ahead := Vector3.FORWARD
var _speed := Vector3.ZERO
var _is_new := true


func _init(look: MouseLook) -> void:
	_look = look


## Starts from wherever the camera was.
func _take_over(camera: Camera3D) -> void:
	_is_new = false
	_speed = Vector3.ZERO
	var way := -camera.global_basis.z
	_ahead = way.slide(Vector3.UP).normalized()
	_look.lowest = LOWEST
	_look.highest = HIGHEST
	_look.face_front()
	_look.tilt = -asin(clampf(way.y, -1.0, 1.0))


func leave() -> void:
	_is_new = true
	_look.lowest = MouseLook.LOWEST
	_look.highest = MouseLook.HIGHEST
	_look.face_front()


func move(camera: Camera3D, run: CrashRun, delta: float, _snap: bool) -> void:
	if _is_new:
		_take_over(camera)
	var way := _look.turned(_ahead) * _ahead
	var side := way.cross(Vector3.UP).normalized()
	var want := side * _between(KEY_A, KEY_D) + way * _between(KEY_S, KEY_W) + Vector3.UP * _between(KEY_Q, KEY_E)
	want = want.limit_length(1.0) * SPEED * (FAST if Input.is_physical_key_pressed(KEY_SHIFT) else 1.0)
	_speed = _speed.lerp(want, glide(GLIDE, delta))
	camera.position += _speed * delta
	keep_above_ground(camera, run, 0.2)
	camera.look_at(camera.position + way)


static func _between(back: Key, ahead: Key) -> float:
	return float(Input.is_physical_key_pressed(ahead)) - float(Input.is_physical_key_pressed(back))
