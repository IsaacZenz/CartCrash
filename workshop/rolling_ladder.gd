class_name RollingLadder
extends AnimatableBody3D
## The staircase on wheels that you climb to reach the top of your cart. It goes where it is told.
## A place is where it stands in the workshop and which way it points: (x, turn, z).

## Where it waits when the workshop opens: left of the cart, steps towards where you start.
const PARKED := Vector3(-3.2, 0.25, -1.3)
## How far from the cart it can be, in metres.
const ROOM := 7.5
## How quickly it catches up with where a friend rolled it.
const GLIDE := 14.0
const LOUD := -16.0

var place := PARKED

var _wanted := PARKED
var _noise := AudioStreamPlayer3D.new()
var _speed := 0.0


func _init() -> void:
	sync_to_physics = false
	collision_layer = Layers.WALKERS
	collision_mask = 0
	add_child(LadderShape.build())
	for solid in LadderShape.solids():
		add_child(solid)
	_noise.stream = load("res://sounds/rumble.wav")
	_noise.volume_db = -80.0
	_noise.position.y = 0.1
	add_child(_noise)


func _ready() -> void:
	put(PARKED)
	reset_physics_interpolation()


static func makes_sense(where: Vector3) -> bool:
	return where.is_finite() and Vector2(where.x, where.z).length() < ROOM + 0.1


## Right away.
func put(where: Vector3) -> void:
	_speed = maxf(_speed, where.distance_to(place) / get_physics_process_delta_time())
	place = where
	_wanted = where
	transform = standing(where)


## Smoothly, over the next moments.
func glide_to(where: Vector3) -> void:
	_wanted = where


static func standing(where: Vector3) -> Transform3D:
	var here := Workshop.place_z()
	# The ground isn't quite flat.
	var high := Hill.height(where.x, here + where.z) - Hill.height(0, here)
	return Transform3D(Basis(Vector3.UP, where.y), Vector3(where.x, high, where.z))


## Whether it could stand there without going through anything except `who`.
func fits(where: Vector3, who: CollisionObject3D) -> bool:
	if Vector2(where.x, where.z).length() > ROOM:
		return false
	var query := PhysicsShapeQueryParameters3D.new()
	query.collision_mask = Layers.CARTS | Layers.WALKERS
	query.exclude = [get_rid(), who.get_rid()]
	var there: Transform3D = get_parent_node_3d().global_transform * standing(where)
	for solid: CollisionShape3D in find_children("*", "CollisionShape3D", false, false):
		query.shape = solid.shape
		query.transform = there
		if get_world_3d().direct_space_state.intersect_shape(query, 1):
			return false
	return true


## Whether someone with their feet here stands on the steps or on top.
func carries(feet: Vector3) -> bool:
	var at := to_local(feet)
	return absf(at.x) < LadderShape.WIDE / 2.0 and absf(at.z) < LadderShape.HALF + 0.1 and at.y > 0.15


func _physics_process(delta: float) -> void:
	if not _wanted.is_equal_approx(place):
		var goal := _wanted
		# The short way around.
		goal.y = place.y + angle_difference(place.y, goal.y)
		var next := place.lerp(goal, 1.0 - exp(-delta * GLIDE))
		put(goal if next.distance_to(goal) < 0.002 else next)
		_wanted = goal
	_rumble(delta)


func _rumble(delta: float) -> void:
	_speed = move_toward(_speed, 0.0, delta * 12.0)
	if _speed > 0.1 and not _noise.playing:
		_noise.play()
	elif _speed <= 0.1 and _noise.playing:
		_noise.stop()
	_noise.volume_db = LOUD + linear_to_db(clampf(_speed / 2.0, 0.01, 1.0))
	_noise.pitch_scale = 1.6
