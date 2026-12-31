class_name CrashView
extends CameraView
## Circles the wreck, then moves in on whoever got thrown.

const CLOSE_UP := 4.2
## Seconds after the crash before moving in.
const CLOSE_UP_AFTER := 0.5

var _angle := 0.0
var _focus := Vector3.ZERO
var _star: Ragdoll


func start(camera: Camera3D, at: Vector3) -> void:
	_focus = at
	_star = null
	# Start from whichever side the camera is already nearer to.
	_angle = 0.5 if camera.position.x >= at.x else PI - 0.5


## Your own Little Guy matters most, then theirs, then a driver.
func consider(ragdoll: Ragdoll, is_mine: bool) -> void:
	if not _star or (ragdoll.is_little and (is_mine or not _star.is_little)):
		_star = ragdoll


func move(camera: Camera3D, run: CrashRun, delta: float, _snap: bool) -> void:
	var mine := run.player.get_global_transform_interpolated().origin
	var theirs := run.rival.get_global_transform_interpolated().origin
	var apart := mine.distance_to(theirs)
	var target := mine.lerp(theirs, 0.5) if apart < 14.0 else mine
	var back := clampf(5.0 + apart * 0.45, 6.5, 10.0)
	if _star and run.clock > CLOSE_UP_AFTER:
		target = _star.torso.get_global_transform_interpolated().origin
		back = CLOSE_UP
		if _is_blocked(camera, target):
			_angle += delta * 2.2
	_angle += delta * 0.22
	_focus = _focus.lerp(target, glide(4.0, delta))
	var want := _focus + Vector3(cos(_angle) * back, 1.0 + back * 0.32, sin(_angle) * back)
	camera.position = camera.position.lerp(want, glide(3.5, delta))
	keep_above_ground(camera, 1.0)
	camera.look_at(_focus + Vector3.UP * 0.4)


## True when a cart or loose part stands between the camera and what it is watching.
func _is_blocked(camera: Camera3D, target: Vector3) -> bool:
	var mask := Layers.CARTS | Layers.DEBRIS
	var query := PhysicsRayQueryParameters3D.create(camera.position, target + Vector3.UP * 0.3, mask)
	return not camera.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
