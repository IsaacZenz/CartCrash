class_name ChaseView
extends CameraView
## Follows behind your cart on the way down. The mouse swings it around the cart.

var _look: MouseLook
## Where the camera would be if you hadn't touched the mouse.
var _from := Vector3.ZERO


func _init(look: MouseLook) -> void:
	_look = look


func move(camera: Camera3D, run: CrashRun, delta: float, snap: bool) -> void:
	var cart := run.mine().global_transform if snap else run.mine().get_global_transform_interpolated()
	var ahead := -cart.basis.z
	ahead.y *= 0.6
	var want := cart.origin - ahead.normalized() * 6.4 + Vector3.UP * 3.3
	if snap:
		_look.face_front()
	_from = want if snap else _from.lerp(want, glide(9.0, delta))
	# The mouse is added after the gliding, so looking around never lags.
	var turned := _look.turned(ahead)
	camera.position = cart.origin + turned * (_from - cart.origin) * _look.zoom
	keep_above_ground(camera, run, 1.0)
	camera.look_at(cart.origin + turned * (ahead * 7.0 + Vector3.UP * 0.9))
