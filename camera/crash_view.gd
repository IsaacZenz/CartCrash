class_name CrashView
extends CameraView
## Circles the wreck, then moves in on whoever got thrown. Once you move the mouse, the
## circling stops and you decide where to look from.

const CLOSE_UP := 4.2
## Seconds after the crash before moving in.
const CLOSE_UP_AFTER := 0.5

var _angle := 0.0
var _focus := Vector3.ZERO
var _star: Ragdoll
var _look: MouseLook
## Where the camera would be if you hadn't touched the mouse.
var _from := Vector3.ZERO
var _is_new := true


func _init(look: MouseLook) -> void:
	_look = look


func start(camera: Camera3D, at: Vector3) -> void:
	_focus = at
	_star = null
	_is_new = true
	# Start from whichever side the camera is already nearer to.
	_angle = 0.5 if camera.position.x >= at.x else PI - 0.5


## Your own Little Guy matters most, then theirs, then a driver.
func consider(ragdoll: Ragdoll, is_mine: bool) -> void:
	if not _star or (ragdoll.is_little and (is_mine or not _star.is_little)):
		_star = ragdoll


func leave() -> void:
	_is_new = true


func move(camera: Camera3D, run: CrashRun, delta: float, _snap: bool) -> void:
	if _is_new:
		_take_over(camera)
	var is_circling := not _look.has_turned()
	var mine := run.mine().get_global_transform_interpolated().origin
	var theirs := run.theirs().get_global_transform_interpolated().origin
	var apart := mine.distance_to(theirs)
	var target := mine.lerp(theirs, 0.5) if apart < 14.0 else mine
	var back := clampf(5.0 + apart * 0.45, 6.5, 10.0)
	if _star and run.clock > CLOSE_UP_AFTER:
		target = _star.torso.get_global_transform_interpolated().origin
		back = CLOSE_UP
		if is_circling and _is_blocked(camera, target):
			_angle += delta * 2.2
	if is_circling:
		_angle += delta * 0.22
	_focus = _focus.lerp(target, glide(4.0, delta))
	var want := _focus + Vector3(cos(_angle) * back, 1.0 + back * 0.32, sin(_angle) * back)
	_from = _from.lerp(want, glide(3.5, delta))
	var out := _from - _focus
	camera.position = _focus + _look.turned(-out) * out * _look.zoom
	keep_above_ground(camera, run, 1.0)
	camera.look_at(_focus + Vector3.UP * 0.4)


## Carries on from where the last view left the camera, so nothing jumps.
func _take_over(camera: Camera3D) -> void:
	_is_new = false
	var out := (camera.position - _focus) / _look.zoom
	_from = _focus + out
	if _look.has_turned():
		_angle = atan2(out.z, out.x)
	_look.face_front()


## True when a cart or loose part stands between the camera and what it is watching.
func _is_blocked(camera: Camera3D, target: Vector3) -> bool:
	var mask := Layers.CARTS | Layers.DEBRIS
	var query := PhysicsRayQueryParameters3D.create(camera.position, target + Vector3.UP * 0.3, mask)
	return not camera.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
