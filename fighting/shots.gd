class_name Shots
extends RefCounted
## Fires things, and decides whom they hit. Runs on the host. Everyone in the way gets hit,
## friends included.

const CHEST := 1.15
const IN_FRONT := 0.5
## Without anyone to aim at, it goes for the chest of someone this far ahead, in metres.
const AHEAD := 8.0

var _scavenge: Scavenge
var _field: ShotField


func _init(scavenge: Scavenge) -> void:
	_scavenge = scavenge
	_field = scavenge.crowd.shots


## Fires at a spot, or straight ahead. It goes up just enough to come down there. `aside` turns it,
## in radians, for people with a poor aim.
func fire(by: Scavenger, kind: String, aside := 0.0, at := Vector3.INF) -> void:
	var what := ShotKind.find(kind)
	var feet := by.walker.global_position
	if at == Vector3.INF:
		var ahead := feet + by.walker.facing() * AHEAD
		at = _scavenge.crowd.context.ground.on_ground(ahead.x, ahead.z) + Vector3.UP * CHEST
	var flat := Vector3(at.x - feet.x, 0, at.z - feet.z)
	var way := flat.normalized().rotated(Vector3.UP, aside)
	var from := feet + Vector3.UP * CHEST + way * IN_FRONT
	var time := maxf(flat.length() - IN_FRONT, 0.5) / what.speed
	var up := (at.y - from.y) / time + what.gravity * time / 2.0
	_field.shoot(by.number, kind, from, way * what.speed + Vector3.UP * up)


func update(delta: float) -> void:
	for number in _field.all.size():
		var shot := _field.all[number]
		if shot.is_live:
			_check(number, shot, shot.velocity * delta)


func _check(number: int, shot: Shot, step: Vector3) -> void:
	for person in _scavenge.people:
		if person.number != shot.by and not person.walker.is_down and _is_hit(person.walker, shot):
			var way := Vector3(shot.velocity.x, 0, shot.velocity.z).normalized()
			var by := _scavenge.people[shot.by]
			var power := shot.kind.power * by.brawler.might()
			_field.end(number, shot.position)
			person.brawler.take_hit(power, way * shot.kind.push, by)
			return
	var ray := PhysicsRayQueryParameters3D.create(shot.position, shot.position + step, Layers.CARTS)
	if _scavenge.crowd.get_world_3d().direct_space_state.intersect_ray(ray):
		_field.end(number, shot.position)


## Between their feet and the top of their head, so jumping over something low works.
func _is_hit(walker: Walker, shot: Shot) -> bool:
	var gap := shot.position - walker.global_position
	var height := (walker.middle().y - walker.global_position.y) * 2.0
	return Vector2(gap.x, gap.z).length() < shot.kind.girth and gap.y > -0.05 and gap.y < height + 0.1
