class_name FirstPersonView
extends CameraView
## Looks through your driver's eyes, on the cart and while being flung off it.

const FIELD := 82.0
const NORMAL_FIELD := 68.0
## Eyes sit a little above and in front of the middle of the head.
const EYES := Vector3(0, 0.05, -0.16)

var _body: Ragdoll
var _hidden_head: Node3D
var _turn := Quaternion.IDENTITY


func start_run() -> void:
	_body = null
	_hidden_head = null


func thrown(ragdoll: Ragdoll) -> void:
	_body = ragdoll


func move(camera: Camera3D, run: CrashRun, delta: float, snap: bool) -> void:
	camera.fov = FIELD
	var head := _find_head(run.player)
	_hide(head)
	var at := head.get_global_transform_interpolated()
	# Turn a little slower than the head does, or tumbling is unwatchable.
	var turn := at.basis.get_rotation_quaternion()
	_turn = turn if snap else _turn.slerp(turn, glide(10.0 if _body else 25.0, delta))
	camera.global_transform = Transform3D(Basis(_turn), at * EYES)
	var ground := Hill.height(camera.position.x, camera.position.z)
	camera.position.y = maxf(camera.position.y, ground + 0.15)


func leave() -> void:
	_hide(null)


func _find_head(cart: Cart) -> Node3D:
	if _body:
		return _body.head.get_child(1)
	for p in cart.parts:
		if p.type == "driver":
			return p.visual.get_node("head")
	return cart


## Your own head would block the view, so it is hidden while you look out of it.
func _hide(head: Node3D) -> void:
	if head == _hidden_head:
		return
	if is_instance_valid(_hidden_head):
		_hidden_head.visible = true
	_hidden_head = head
	if head:
		head.visible = false
