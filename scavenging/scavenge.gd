class_name Scavenge
extends Node
## The scramble for scrap after a crash. Runs on the host, which decides who picks up what,
## who hits whom, and when it is over.

signal finished

## A nap is skipped through at this speed, when nobody on your team is awake.
const SKIP_SPEED := 3.0
## Seconds of lying there before it speeds up, so you can enjoy the landing.
const SKIP_AFTER := 1.5

var crowd: Crowd
var loot: LootList
var people: Array[Scavenger] = []
var thrown := ThrownLimbs.new(self)
var shots: Shots
## Seats on your cart that play by themselves. Only tests use this.
var bots: Array[String] = []

var _asleep_for := 0.0
var _is_skipping := false


func _init(on: Crowd, list: LootList) -> void:
	crowd = on
	loot = list
	shots = Shots.new(self)
	loot.perfect_found.connect(func(chunk: Debris) -> void: chunk.make_perfect())


func _ready() -> void:
	set_physics_process(false)


## `feet` has the FootInput of each seat on your cart that a person plays.
func start(seconds: float, feet: Dictionary) -> void:
	crowd.assemble(crowd.starting_rows())
	crowd.time_left = seconds
	crowd.knocked.connect(func(_who: int, ragdoll: Ragdoll) -> void: loot.watch(ragdoll))
	crowd.spoils.fell.connect(loot.add_spoils)
	for who in crowd.walkers.size():
		var walker := crowd.walkers[who]
		if walker.is_mine() and feet.has(walker.type):
			walker.listen_to(feet[walker.type])
		var person := Scavenger.new(who, self)
		people.append(person)
		if not walker.is_mine():
			var kind := RivalKind.of(walker.member)
			walker.pace = ScavengerBrain.PACE * kind.pace_of(RivalKind.number_of(walker.member))
			person.brawler.toughness = kind.toughness
			person.brain = ScavengerBrain.new(person, self, kind)
		elif walker.type in bots:
			person.brain = ScavengerBrain.new(person, self, RivalKind.find("townsfolk"))
	set_physics_process(true)


func finish() -> void:
	set_physics_process(false)
	_skip(false)
	for person in people:
		person.carrying.drop_all()
		crowd.hint(person.number, "")
	finished.emit()


func _exit_tree() -> void:
	_skip(false)
	# These point at each other, so they would never be cleaned up by themselves.
	for person in people:
		person.brawler = null
		person.gear = null
		person.brain = null


func _physics_process(delta: float) -> void:
	crowd.time_left -= delta
	for person in people:
		person.update(delta, crowd)
		if person.walker.is_mine():
			crowd.hint(person.number, GrabWords.describe(person))
	thrown.update(delta)
	shots.update(delta)
	_check_naps(delta)
	if crowd.time_left <= 0.0:
		crowd.time_left = 0.0
		finish()


## Nobody should have to wait while their whole team is out cold.
func _check_naps(delta: float) -> void:
	var team := people.filter(func(person: Scavenger) -> bool: return person.walker.is_mine())
	if team.all(func(person: Scavenger) -> bool: return person.walker.is_down):
		_asleep_for += delta
	else:
		_asleep_for = 0.0
	_skip(_asleep_for > SKIP_AFTER)


func _skip(is_wanted: bool) -> void:
	if is_wanted != _is_skipping:
		_is_skipping = is_wanted
		Engine.time_scale = SKIP_SPEED if is_wanted else 1.0
