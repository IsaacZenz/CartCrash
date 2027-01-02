class_name FirstPersonView
extends CameraView
## Looks through your own eyes, on the cart and while being flung off it.

const FIELD := 82.0
const NORMAL_FIELD := 68.0
## From the middle of the head to the eyes.
const EYES := Vector3(0, 0.03, -0.08)

var _seat := "driver"
var _body: Ragdoll
var _landed := false
var _seated: PersonModel
var _turn := Quaternion.IDENTITY


func start_run(seat: String) -> void:
	_seat = seat
	_body = null
	_landed = false
	_seated = null


func thrown(ragdoll: Ragdoll) -> void:
	if ragdoll.part.type == _seat:
		_body = ragdoll


## There is little to see from the ground, so someone else films the rest.
func is_over() -> bool:
	_landed = _landed or (_body and _body.has_landed())
	return _landed


func move(camera: Camera3D, run: CrashRun, delta: float, snap: bool) -> void:
	camera.fov = FIELD
	_hide_head(run.mine())
	var at := _find_head(run.mine())
	# Turn a little slower than the head does, or tumbling is unwatchable.
	var turn := at.basis.get_rotation_quaternion()
	_turn = turn if snap else _turn.slerp(turn, glide(10.0 if _body else 25.0, delta))
	camera.global_transform = Transform3D(Basis(_turn), at * EYES)
	var ground := run.context.ground.height(camera.position.x, camera.position.z)
	camera.position.y = maxf(camera.position.y, ground + 0.15)


func leave() -> void:
	if _body:
		_body.hide_head(false)
	if is_instance_valid(_seated):
		_seated.put_back("head")
		_seated.sit()
	_seated = null


func _find_head(cart: Cart) -> Transform3D:
	if _body:
		return _body.head.get_global_transform_interpolated()
	var me := _find_me(cart)
	var head_at: Vector3 = BodyPlan.make(me.def.body_scale).head.at
	return me.visual.get_global_transform_interpolated().translated_local(head_at)


## Your own head would block the view, so it is hidden while you look out of it.
func _hide_head(cart: Cart) -> void:
	if _body:
		_body.hide_head(true)
	elif not _seated:
		_seated = _find_me(cart).visual
		_seated.take_off(["head"])
		_seated.sit()


func _find_me(cart: Cart) -> CartPart:
	for p in cart.parts:
		if p.type == _seat:
			return p
	return null
