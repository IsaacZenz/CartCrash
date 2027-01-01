class_name Builder
extends CharacterBody3D
## You, walking around the cart and looking at it through your own eyes.

signal control_changed(has_control: bool)

const SPEED := 3.2
const QUICK := 5.5
const JUMP := 4.6
const GRAVITY := 11.0
const EYES := 1.6
const EYES_LOW := 0.75
const TURN_SPEED := 0.0023
const FIELD := 72.0
## How far you can wander from the cart, in metres.
const ROOM := 9.0

## Whether the mouse looks around. It doesn't while a box is open.
var has_control := false
var camera := Camera3D.new()
## Set while rolling the ladder: 1 is not slowed at all.
var burden := 1.0

var _eyes := EYES


func _init() -> void:
	collision_layer = 0
	collision_mask = Layers.GROUND | Layers.CARTS | Layers.WALKERS
	# Steep and sticky enough to walk up and down the ladder.
	floor_max_angle = deg_to_rad(55.0)
	floor_snap_length = 0.3
	# LadderPusher takes you along with the ladder, turns included.
	platform_floor_layers = 0
	var shape := CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	shape.shape.radius = 0.25
	shape.shape.height = 1.1
	shape.position.y = 0.55
	add_child(shape)
	camera.top_level = true
	camera.near = 0.05
	camera.far = 400.0
	camera.fov = FIELD
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(camera)


func _ready() -> void:
	camera.make_current()
	face(Vector3(0, 0.9, 0))
	_process(0.0)


## Turns to look at a spot in the workshop.
func face(spot: Vector3) -> void:
	var to := spot - (position + Vector3.UP * EYES)
	camera.rotation = Vector3(atan2(to.y, Vector2(to.x, to.z).length()), atan2(-to.x, -to.z), 0)


func take_control() -> void:
	has_control = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	control_changed.emit(true)


func release_control() -> void:
	has_control = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	control_changed.emit(false)


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and has_control:
		release_control()


## Returns true when the event was a look around.
func look(event: InputEvent) -> bool:
	if event is not InputEventMouseMotion:
		return false
	camera.rotation.y -= event.screen_relative.x * TURN_SPEED
	camera.rotation.x = clampf(camera.rotation.x - event.screen_relative.y * TURN_SPEED, -1.5, 1.5)
	return true


func _process(delta: float) -> void:
	var wanted := EYES_LOW if is_low() else EYES
	_eyes = lerpf(_eyes, wanted, 1.0 - exp(-delta * 12.0))
	camera.global_position = get_global_transform_interpolated().origin + Vector3.UP * _eyes


func _physics_process(delta: float) -> void:
	var step := Vector3(
		float(_held(KEY_D, KEY_RIGHT)) - float(_held(KEY_A, KEY_LEFT)), 0,
		float(_held(KEY_S, KEY_DOWN)) - float(_held(KEY_W, KEY_UP)))
	step = step.normalized().rotated(Vector3.UP, camera.rotation.y) * _speed()
	velocity.x = move_toward(velocity.x, step.x, delta * 30.0)
	velocity.z = move_toward(velocity.z, step.z, delta * 30.0)
	velocity.y -= GRAVITY * delta
	if is_on_floor() and _held(KEY_SPACE) and burden == 1.0:
		velocity.y = JUMP
	move_and_slide()
	var flat := Vector2(position.x, position.z).limit_length(ROOM)
	position = Vector3(flat.x, position.y, flat.y)


func _speed() -> float:
	return SPEED * burden if burden < 1.0 or not _held(KEY_SHIFT) else QUICK


func is_low() -> bool:
	return _held(KEY_C)


func _held(key: Key, other := KEY_NONE) -> bool:
	return has_control and (Input.is_physical_key_pressed(key) or Input.is_physical_key_pressed(other))
