class_name LittleGuyView
extends CameraView
## Stays close to one Little Guy, in his chair and in the air. The mouse swings it around him. For replays.

const BACK := 2.9
const UP := 0.9
## How fast it follows him. In the air he would leave the picture otherwise.
const FOLLOW := 12.0
## How fast it gets behind him when the cart turns.
const SWING := 2.5

var _look: MouseLook
var _is_mine: bool
var _seat: CartPart
## Him as a floppy body, once he is off.
var _body: Ragdoll
var _focus := Vector3.ZERO
var _ahead := Vector3.FORWARD
var _is_new := true


func _init(look: MouseLook, is_mine: bool) -> void:
	_look = look
	_is_mine = is_mine


func follow(run: CrashRun) -> void:
	_body = null
	_is_new = true
	var cart := run.mine() if _is_mine else run.theirs()
	_seat = cart.parts[cart.parts.find_custom(func(p: CartPart) -> bool: return p.is_little_guy())]
	cart.rider_lost.connect(func(_cart: Cart, is_little: bool, ragdoll: Ragdoll) -> void:
		if is_little:
			_body = ragdoll)


func leave() -> void:
	_is_new = true


func move(camera: Camera3D, run: CrashRun, delta: float, snap: bool) -> void:
	if _is_new:
		_look.face_front()
	var is_jump := snap or _is_new
	_is_new = false
	var spot := _body.torso if _body else _seat.visual
	var at := spot.get_global_transform_interpolated().origin + Vector3.UP * (0.0 if _body else 0.3)
	_focus = at if is_jump else _focus.lerp(at, glide(FOLLOW, delta))
	if not _body:
		var cart := run.mine() if _is_mine else run.theirs()
		var way := (-cart.get_global_transform_interpolated().basis.z).slide(Vector3.UP).normalized()
		# A cart on its nose points nowhere along the ground.
		if way:
			_ahead = way if is_jump else _ahead.slerp(way, glide(SWING, delta)).normalized()
	var out := (Vector3.UP * UP - _ahead * BACK) * _look.zoom
	camera.position = _focus + _look.turned(_ahead) * out
	keep_above_ground(camera, run, 0.3)
	camera.look_at(_focus)
