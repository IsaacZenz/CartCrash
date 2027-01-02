class_name Crosser
extends Obstacle
## Runs across the road when a cart comes. When it is hit it tumbles, and some get up and go on.

## How far beside the road it starts and stops.
const ASIDE := 3.0
## How quickly it follows the ground up and down.
const CLING := 8.0

## Which side it runs to: 1 is right.
var way := 1.0
var _is_crossing := false
var _is_done := false


## Waits beside the road.
func wait(z: float, to: float) -> void:
	way = to
	var x := _ground.road_x(z) - way * (Ground.TRACK + ASIDE)
	position = _ground.on_ground(x, z) + Vector3.UP * def.size.y / 2.0
	basis = Basis(Vector3.UP, -PI / 2.0 * way)


func step(delta: float, gap: float) -> void:
	_since_hit += delta
	_block_again(gap)
	if _is_done or _is_rising:
		_wake(gap)
	if _is_crossing:
		_cross()
	elif _since_hit < INF:
		if def.gets_up and _since_hit > def.gets_up and gap > WAKE:
			_rise(delta)
	elif not _is_done and gap < def.notices:
		_set_off()


func _set_off() -> void:
	_is_crossing = true
	freeze = false
	gravity_scale = 0.0
	lock_rotation = not def.tumbles


func _cross() -> void:
	var aside := (position.x - _ground.road_x(position.z)) * way
	if aside > Ground.TRACK + ASIDE:
		_is_crossing = false
		_is_done = true
		freeze = true
		return
	var ground := _ground.height(position.x, position.z) + def.size.y / 2.0
	linear_velocity = Vector3(way * def.speed, (ground - position.y) * CLING, 0)
	if def.tumbles:
		angular_velocity = Vector3(0, 0, -way * def.speed * 2.0 / def.size.y)


func _give_way() -> void:
	_is_crossing = false
	gravity_scale = 1.0
	lock_rotation = false


func _rise(delta: float) -> void:
	super(delta)
	if not _is_rising:
		rotation = Vector3(0, -PI / 2.0 * way, 0)
		_set_off()
