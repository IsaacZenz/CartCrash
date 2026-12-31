class_name Scavenger
extends RefCounted
## One person after the crash, as the host sees them: who they are, what they carry, how they
## fight, and who decides for them.

## Seconds on the ground after a knockout.
const OUT_TIME := 5.0

var number: int
var walker: Walker
var carrying: Carrying
var brawler: Brawler
## Null for people who play on a computer.
var brain: ScavengerBrain
var _down_for := 0.0


func _init(who: int, scavenge: Scavenge) -> void:
	number = who
	walker = scavenge.crowd.walkers[who]
	carrying = Carrying.new(walker, scavenge.loot, scavenge.crowd)
	brawler = Brawler.new(self, scavenge)


## True when they won't get up any more in this run.
func is_out() -> bool:
	return walker.is_down and not Limbs.can_get_up(walker.missing)


func update(delta: float, crowd: Crowd) -> void:
	if walker.is_down:
		_lie_there(delta, crowd)
		return
	if brain:
		brain.think(delta)
	walker.walk(delta)
	carrying.update()
	brawler.update(delta)


func go_down(velocity: Vector3, crowd: Crowd) -> Ragdoll:
	carrying.drop_all()
	_down_for = 0.0
	return crowd.knock(number, velocity)


func _lie_there(delta: float, crowd: Crowd) -> void:
	_down_for += delta
	var body := crowd.fallen[number]
	if _down_for < OUT_TIME or not Limbs.can_get_up(body.missing):
		walker.missing = body.missing.duplicate()
		return
	var at := body.torso.global_position
	crowd.rise(number, Hill.on_ground(at.x, at.z), walker.rotation.y)
	brawler.recover()
