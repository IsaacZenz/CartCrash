class_name Scavenger
extends RefCounted
## One person after the crash, as the host sees them: who they are, what they carry, how they
## fight, and who decides for them.

## Seconds on the ground after a knockout.
const OUT_TIME := 5.0
## Rivals leave someone who just got up alone for this many seconds, so nobody is kept down forever.
const MERCY := 3.0

var number: int
var walker: Walker
var carrying: Carrying
var brawler: Brawler
var gear: GearUse
## Null for people who play on a computer.
var brain: ScavengerBrain
var _crew: Crew
var _down_for := 0.0
var _up_for := MERCY


func _init(who: int, scavenge: Scavenge) -> void:
	number = who
	_crew = scavenge.crowd.context.crew
	walker = scavenge.crowd.walkers[who]
	carrying = Carrying.new(walker, scavenge.loot, scavenge.crowd)
	brawler = Brawler.new(self, scavenge)
	gear = GearUse.of(self, scavenge)


func update(delta: float, crowd: Crowd) -> void:
	if walker.is_down:
		_lie_there(delta, crowd)
		return
	_up_for += delta
	if brain:
		brain.think(delta)
	walker.walk(delta)
	carrying.update()
	gear.update(delta)
	brawler.update(delta)


## Whether a rival may go for them.
func is_fair_game() -> bool:
	return not walker.is_down and _up_for >= MERCY


## People won't hold back like rivals do, so between teams of players nothing hurts someone who just got up.
func is_safe() -> bool:
	return _crew.is_battle() and _up_for < MERCY


## Nobody hits others while nothing can hurt them.
func end_safety() -> void:
	_up_for = MERCY


func go_down(velocity: Vector3, crowd: Crowd) -> Ragdoll:
	carrying.drop_all()
	_down_for = 0.0
	crowd.spoils.fall(number, walker, velocity)
	return crowd.knock(number, velocity)


func _lie_there(delta: float, crowd: Crowd) -> void:
	_down_for += delta
	gear.lie_still()
	var body := crowd.fallen[number]
	if _down_for < OUT_TIME:
		walker.missing = body.missing.duplicate()
		return
	var at := body.torso.global_position
	crowd.rise(number, crowd.context.ground.on_ground(at.x, at.z), walker.rotation.y)
	brawler.recover()
	_up_for = 0.0
