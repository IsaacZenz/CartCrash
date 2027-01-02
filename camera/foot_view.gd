class_name FootView
extends CameraView
## You on your own two feet, or however many are left. Third person looks over your shoulder,
## first person through your eyes. The mouse turns you around.

const BACK := 3.6
const SHOULDER := 0.55
const FIELD := 74.0
const EYES := Vector3(0, 0.05, -0.12)

var is_first_person := false

var _look: MouseLook
var _walker: Walker
var _fallen: Ragdoll
## Which way you faced when you got up, before the mouse turned you.
var _ahead := Vector3.FORWARD
var _focus := Vector3.ZERO


func _init(look: MouseLook) -> void:
	_look = look


## `ragdoll` is their floppy body while they are knocked out.
func watch(walker: Walker, ragdoll: Ragdoll) -> void:
	if walker != _walker:
		_walker = walker
		_ahead = walker.facing()
		_look.face_front()
		_focus = _find_focus()
	_fallen = ragdoll


## The direction you look in, along the ground.
func yaw() -> float:
	var way := _look.turned(_ahead) * _ahead
	return atan2(-way.x, -way.z)


func move(camera: Camera3D, run: CrashRun, delta: float, snap: bool) -> void:
	camera.fov = FIELD
	var way := _look.turned(_ahead) * _ahead
	var sees_self := not is_first_person or _walker.is_down
	_show_head(sees_self)
	if not sees_self:
		var head: Vector3 = _walker.body.global_transform * _walker.body.places().head.origin
		camera.position = head + Basis(Vector3.UP, yaw()) * EYES
		camera.look_at(camera.position + way)
		return
	_focus = _find_focus() if snap else _focus.lerp(_find_focus(), glide(14.0, delta))
	var side := way.cross(Vector3.UP).normalized()
	camera.position = _focus + side * SHOULDER - way * BACK * _look.zoom + Vector3.UP * 0.35
	keep_above_ground(camera, run, 0.3)
	camera.look_at(_focus + side * SHOULDER + way * 6.0)


func leave() -> void:
	if is_instance_valid(_walker):
		_show_head(true)
	_walker = null


func _find_focus() -> Vector3:
	if _walker.is_down and _fallen:
		return _fallen.torso.get_global_transform_interpolated().origin + Vector3.UP * 0.5
	var height := 0.7 if Limbs.legs(_walker.missing) == 0 else 1.5
	return _walker.get_global_transform_interpolated().origin + Vector3.UP * height


func _show_head(is_shown: bool) -> void:
	if is_shown:
		_walker.body.model.put_back("head")
	else:
		_walker.body.model.take_off(["head"])
