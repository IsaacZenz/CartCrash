class_name Chicken
extends Node3D
## A chicken on the loose. On the host Coop tells it whom to go after. On a friend's computer it
## only goes where the host says.

const GRAVITY := 12.0
## Faster than a rival on foot, in m/s.
const RUN := 4.6
const STROLL := 1.3
## How quickly it turns towards where it wants to go.
const TURN := 5.0
const HOP := 1.6
## Seconds before it picks another way to wander.
const WANDER := 1.4

## How much longer it is angry enough to chase people, in seconds.
var fury := 12.0
var velocity := Vector3.ZERO
## The dice of the run.
var luck: Luck

var _ground: Ground
var _model := ChickenModel.new()
var _way := Vector3.FORWARD
var _wander_for := 0.0
var _last_place := Vector3.ZERO


func _init(ground: Ground) -> void:
	_ground = ground


func _ready() -> void:
	add_child(_model)
	_last_place = position


## One step. `prey` is where to run to, or INF to wander about.
func move(delta: float, prey: Vector3) -> void:
	var speed := STROLL
	if prey != Vector3.INF:
		speed = RUN
		_way = (prey - position) * Vector3(1, 0, 1)
	else:
		_wander(delta)
	# It flaps enough to steer in the air as well.
	var ahead := _way.normalized() * speed
	velocity.x = lerpf(velocity.x, ahead.x, 1.0 - exp(-delta * TURN))
	velocity.z = lerpf(velocity.z, ahead.z, 1.0 - exp(-delta * TURN))
	velocity.y -= GRAVITY * delta
	var ground := _ground.height(position.x, position.z)
	if position.y <= ground and velocity.y <= 0.0:
		velocity.y = HOP if speed == RUN else 0.0
	position += velocity * delta
	position.y = maxf(position.y, _ground.height(position.x, position.z))
	if Vector2(velocity.x, velocity.z).length() > 0.2:
		rotation.y = lerp_angle(rotation.y, atan2(-velocity.x, -velocity.z), 1.0 - exp(-delta * 12.0))


func _wander(delta: float) -> void:
	_wander_for -= delta
	if _wander_for < 0.0:
		_wander_for = WANDER
		_way = Vector3.FORWARD.rotated(Vector3.UP, luck.randf() * TAU)


## Flaps by how fast it goes, which works the same on every computer.
func _physics_process(delta: float) -> void:
	var speed := position.distance_to(_last_place) / delta
	_last_place = position
	_model.effort = lerpf(_model.effort, clampf(speed / RUN, 0.0, 1.0), 1.0 - exp(-delta * 8.0))
