class_name Coop
extends Node3D
## Lets chickens out of their cages in a crash, and sends them after the other team. The host
## decides, and a friend's computer repeats it through Replay.

signal let_out(cart: Cart, index: int, chicken: Chicken)
signal pecked(at: Vector3)

const HOP := Vector3(2.5, 5.0, 2.5)
## Close enough to peck, in metres.
const REACH := 0.8

## Off when another computer decides.
var decides := true

var _run: CrashRun
## Each loose chicken, and the team it came with.
var _loose := {}


func _init(run: CrashRun) -> void:
	_run = run
	for cart: Cart in [run.blue, run.red]:
		cart.crashed.connect(_on_crashed.bind(cart))


## Lets out the chicken in this part, which is a number in the cart's list.
func open(cart: Cart, index: int) -> Chicken:
	var cage := cart.parts[index]
	cage.open()
	var chicken := Chicken.new(_run.context.ground)
	chicken.luck = _run.luck
	chicken.position = cart.to_global(cage.at) + Vector3.UP * 0.4
	chicken.velocity = Vector3(_run.luck.either(HOP.x), HOP.y, _run.luck.either(HOP.z))
	add_child(chicken)
	_loose[chicken] = cage.team
	let_out.emit(cart, index, chicken)
	return chicken


func _on_crashed(_at: Vector3, strength: float, cart: Cart) -> void:
	if not decides or strength < CrashRun.REAL_CRASH:
		return
	for index in cart.parts.size():
		var part := cart.parts[index]
		if part.def.has_chicken and part.attached and not part.is_open:
			part.is_open = true
			# Things can't be added during a physics step. This still comes before the cage may
			# break off, so its wreck is empty.
			open.call_deferred(cart, index)


func _physics_process(delta: float) -> void:
	if not decides:
		return
	for chicken: Chicken in _loose:
		var prey := _find_prey(chicken)
		chicken.move(delta, prey.walker.global_position if prey else Vector3.INF)
		if prey:
			chicken.fury -= delta
			_try_to_peck(chicken, prey)


## The nearest rival who is on their feet, or null.
func _find_prey(chicken: Chicken) -> Scavenger:
	if _run.phase != CrashRun.Phase.SCAVENGE or chicken.fury <= 0.0:
		return null
	var nearest: Scavenger = null
	var gap := INF
	for person in _run.scavenge.people:
		var away := person.walker.global_position.distance_to(chicken.position)
		if person.brain and person.walker.team != _loose[chicken] and not person.walker.is_down and away < gap:
			nearest = person
			gap = away
	return nearest


func _try_to_peck(chicken: Chicken, prey: Scavenger) -> void:
	var gap := prey.walker.global_position - chicken.position
	if Vector2(gap.x, gap.z).length() < REACH and not prey.brain.is_panicking():
		prey.brain.get_pecked(chicken)
		pecked.emit(chicken.position)
