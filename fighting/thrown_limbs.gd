class_name ThrownLimbs
extends RefCounted
## Arms and legs in the air, and who they hit. Runs on the host.

const SPEED := 11.0
const LIFT := 2.5
const SPIN := 12.0
const POWER := 0.7
const CLOSE := 0.8
## After this many seconds it is just lying around again.
const FLIGHT := 1.5

var _scavenge: Scavenge
## Each is {loot, by, age}.
var _flying: Array[Dictionary] = []


func _init(scavenge: Scavenge) -> void:
	_scavenge = scavenge


func throw(by: Scavenger) -> void:
	var facing := by.walker.facing()
	var limb := by.carrying.put_down(Vector3.ZERO, by.carrying.ready_one())
	limb.let_go(facing * SPEED + Vector3.UP * LIFT, _scavenge.crowd.luck.any_way(SPIN))
	_flying.append({loot = limb, by = by, age = 0.0})
	_scavenge.crowd.swing(by.number, true)


func update(delta: float) -> void:
	for flight: Dictionary in _flying.duplicate():
		flight.age += delta
		if flight.age > FLIGHT or not flight.loot.is_free() or _hit_someone(flight):
			_flying.erase(flight)


func _hit_someone(flight: Dictionary) -> bool:
	for person in _scavenge.people:
		if person == flight.by or person.walker.is_down:
			continue
		if person.walker.middle().distance_to(flight.loot.at()) < CLOSE:
			var way: Vector3 = flight.loot.bodies[0].linear_velocity.normalized()
			person.brawler.take_hit(POWER, Vector3(way.x, 0, way.z) * 4.0, flight.by)
			return true
	return false
