class_name OnlineRivals
## The part of the online test about rivals: a full crew of every kind, and what they fire. Prints
## what each computer saw, for tools/check_online.py.

const CREWS := {
	"Soapbox": ["granny/0", "police/1", "prisoner/2"],
	"Brick": ["pirate/0", "builder/1", "farmer/2", "businessman/3"],
	"Lancer": ["trooper/0", "granny/1", "builder/2"],
}
## What their cart has up its sleeve. All of these are fired.
const CARTS := {"Soapbox": "Sand Fort", "Brick": "Snack Van", "Lancer": "Whaler"}


## Puts the crew for this cart on the next rival's.
static func board(duel: Duel) -> void:
	duel.rivals.assign(CREWS[duel.cart_name])
	var rival := LevelCarts.make(duel.rng, duel.rivals.size(), Level.new(10), CARTS[duel.cart_name])
	duel.rival_plan = rival.plan
	duel.trick = rival.trick


static func watch(run: CrashRun, is_host: bool) -> void:
	var crowd := run.crowd
	run.started.connect(func() -> void: print("TRICK ", run.setup.trick))
	run.rival.fired.connect(func(_number: int, part: CartPart) -> void: print("FIRED rival ", part.type))
	crowd.assembled.connect(func(_rows: Array) -> void:
		var who := crowd.walkers.map(func(walker: Walker) -> String: return walker.member + ":" + walker.weapon)
		print("CREW ", " ".join(who)))
	crowd.knocked.connect(func(who: int, _ragdoll: Ragdoll) -> void: print("KNOCKED ", who))
	crowd.shots.shot.connect(func(who: int, kind: String, _at: Vector3, _velocity: Vector3) -> void:
		print("SHOT %d %s" % [who, kind]))
	crowd.shots.ended.connect(func(number: int, _at: Vector3) -> void: print("SHOT ENDED ", number))
	crowd.hat_lost.connect(func(who: int) -> void: print("HAT ", who))
	crowd.spoils.fell.connect(func(who: int, things: Array[LooseScrap]) -> void:
		print("SPOILS %d %s" % [who, things.map(func(thing: LooseScrap) -> String: return thing.title)]))
	if is_host:
		crowd.assembled.connect(func(_rows: Array) -> void: _start_trouble.call_deferred(run))


## Not every run has someone who fires, or loses their helmet, in the few seconds of the test.
static func _start_trouble(run: CrashRun) -> void:
	var last: Scavenger = run.scavenge.people[-1]
	run.scavenge.shots.fire(last, "laser", 0.3)
	run.scavenge.shots.fire(last, "purse", -0.3)
	run.crowd.shots.end(0, last.walker.middle())
	run.crowd.knock_hat_off(last.number)
	for person in run.scavenge.people:
		if person.walker.weapon in ["hoe", "briefcase"]:
			person.go_down(Vector3.UP * 2.0, run.crowd)
