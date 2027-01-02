class_name Bolt
extends Node3D
## The one bolt of a crossbow: on the crossbow, in the air, or lying somewhere until you fetch it.
## The host moves it.

enum State { LOADED, FLYING, FALLING, LYING }

const SPEED := 28.0
const GRAVITY := 9.0
## How near it has to pass to hit someone, in metres.
const WIDTH := 0.45
const LONG := 0.5

var state := State.LOADED

var _ground: Ground
var _velocity := Vector3.ZERO


func _init(ground: Ground) -> void:
	_ground = ground
	visible = false
	add_child(CrossbowLook.make_bolt(LONG))
	var marker := Label3D.new()
	marker.text = "BOLT"
	marker.font_size = 30
	marker.outline_size = 10
	marker.fixed_size = true
	marker.pixel_size = 0.0008
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	marker.position.y = 0.5
	add_child(marker)


func shoot(from: Vector3, way: Vector3) -> void:
	_velocity = way * SPEED
	look_at_from_position(from, from + way)
	reset_physics_interpolation()
	state = State.FLYING


## One step of flying. Returns the person it hit, or null.
func fly(delta: float, people: Array[Scavenger], by: Scavenger) -> Scavenger:
	if state not in [State.FLYING, State.FALLING]:
		return null
	_velocity.y -= GRAVITY * delta
	var from := global_position
	var to := from + _velocity * delta
	var hit := _find_person(from, to, people, by) if state == State.FLYING else null
	if hit:
		drop()
		return hit
	var ray := PhysicsRayQueryParameters3D.create(from, to, Layers.GROUND | Layers.CARTS)
	var wall := get_world_3d().direct_space_state.intersect_ray(ray)
	if wall and state == State.FLYING and wall.collider is Cart:
		drop()
	elif wall or to.y < _ground.height(to.x, to.z):
		_lie_down(to)
	else:
		look_at_from_position(to, to + _velocity)
	return null


## Falls down right where it is.
func drop() -> void:
	state = State.FALLING
	_velocity = Vector3(0, 1.5, 0.1)


## Sticks out of the ground, where you can see it.
func _lie_down(at: Vector3) -> void:
	state = State.LYING
	var spot := _ground.on_ground(at.x, at.z) + Vector3.UP * LONG * 0.4
	look_at_from_position(spot, spot + Vector3(0.3, -1.0, 0.2))


func _find_person(from: Vector3, to: Vector3, people: Array[Scavenger], by: Scavenger) -> Scavenger:
	for person in people:
		if person == by or person.walker.is_down:
			continue
		var middle := person.walker.middle()
		var near := Geometry3D.get_closest_point_to_segment(middle, from, to)
		var gap := middle - near
		if Vector2(gap.x, gap.z).length() < WIDTH and absf(gap.y) < middle.y - person.walker.global_position.y + 0.1:
			return person
	return null
