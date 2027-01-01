class_name CrashRun
extends Node3D
## One trip down the hill: two carts, one crash. Everything that belongs to the run is a
## child of this node, so removing it cleans up the whole mess.

signal started
signal crash_started(at: Vector3)
## Who won is known now. `crashed` is false when the carts missed each other.
signal decided(crashed: bool)
signal finished(crashed: bool)

enum Phase { READY, RIDE, CRASH, SCAVENGE, RESULT }

const START_SPEED := 6.0
const PLAYER_TRIM := Color("a8713f")
const RIVAL_TRIM := Color("7d6f78")
## A cart starts with its lowest point this far above the road.
const DROP := 0.13
## Seconds before a ride counts as missed, for each metre of slope.
const RIDE_LIMIT := 0.2
const CRASH_TIME := 5.5
## Seconds to grab scrap after the crash.
const SCAVENGE_TIME := 60.0
## A softer touch than this (m/s) doesn't count as the crash.
const REAL_CRASH := 2.0

## Carts slower than this (m/s) for this many seconds won't meet any more.
const STILL := 0.6
const PATIENCE := 2.0

var phase := Phase.READY
## Seconds since this phase began.
var clock := 0.0
var player: Cart
var rival: Cart
## Scrap the rival is carrying.
var cargo: CargoLoad
## Cash your Little Guy may drop.
var purse: Purse
## Chickens that got out of their cage.
var coop: Coop
## The big weapons, and what they fired.
var guns: Guns
## What stands and runs on the road.
var course: Course
## Everyone who runs around after the crash.
var crowd: Crowd
## Null on a friend's computer.
var scavenge: Scavenge
## 0 skips the scramble for scrap.
var scavenge_time := SCAVENGE_TIME
## What this run was built from.
var setup: RunSetup
var player_pilot: Pilot
## Your friends, also when one of them drives. Null when you have none.
var passenger_pilot: Pilot
var rival_pilot: Pilot
## The seat this computer plays. See Crew.SEATS.
var my_seat := "driver"
## The FootInput of each seat on your cart that a person plays.
var feet := {}

var _still_for := 0.0


func _init(from: RunSetup) -> void:
	setup = from
	# Steering has to be decided before the carts move in the same step.
	process_physics_priority = -2
	Crew.cast = setup.cast
	Crew.gear = setup.gear.duplicate(true)
	Crew.rivals = setup.rivals
	# Everything below needs the ground to stand on.
	Hill.use(Level.new(setup.beaten))
	player = Cart.new(setup.player_plan, "blue", PLAYER_TRIM)
	rival = Cart.new(setup.rival_plan, "red", RIVAL_TRIM)
	rival.driver_skill = RivalCarts.DRIVER_SKILL
	_place(player, setup.player_plan, 0.0, Hill.start_z(), 0.0)
	_place(rival, setup.rival_plan, setup.rival_x, -Hill.start_z(), PI)
	cargo = CargoLoad.new(rival, setup.cargo_size, setup.cargo_seed)
	cargo.electrical = setup.electrical
	purse = Purse.new(self)
	add_child(purse)
	coop = Coop.new(self)
	add_child(coop)
	guns = Guns.new([player, rival])
	add_child(guns)
	course = Course.new(self, Hill.level)
	add_child(course)
	crowd = Crowd.new(self)
	add_child(crowd)
	_prepare_scavenge()


func start_ride() -> void:
	_enter(Phase.RIDE)
	for cart: Cart in [player, rival]:
		cart.freeze = false
		cart.launch(START_SPEED)
	started.emit()


## Someone on your cart fires something. False when that does nothing. `who` is their seat, from Crew.SEATS.
func fire(who: String, number: int) -> bool:
	var all := player.triggers.all()
	var is_on := phase in [Phase.RIDE, Phase.CRASH] and number > 0 and number <= all.size()
	return is_on and player.triggers.who_fires(all[number - 1]) == who and player.triggers.pull(number)


## Losing both Little Guys counts for nobody, and is run again.
func is_won() -> bool:
	return player.has_little_guy() and not rival.has_little_guy()


## The part of yours that pays for coming through the crash whole, or null. Only the one that pays
## best counts, or a cart full of gnomes would beat winning.
func survivor() -> CartPart:
	var best: CartPart = null
	for part in player.parts:
		if part.attached and part.def.survival_bonus > (best.def.survival_bonus if best else 0):
			best = part
	return best


## Who is still aboard and how many parts are left, in a few words.
func outcome() -> String:
	return "yours: %s %d parts, theirs: %s %d parts, got %s" % [
		"in" if player.has_little_guy() else "out", player.attached_count(),
		"in" if rival.has_little_guy() else "out", rival.attached_count(), Materials.words(crowd.earned)]


func _place(cart: Cart, plan: Array[PlannedPart], x: float, z: float, facing: float) -> void:
	cart.position = Vector3(x, Hill.height(x, z) + DROP - CartCheck.of(plan).lowest, z)
	cart.basis = Basis(Vector3.RIGHT, Hill.slope(x, z)) * Basis(Vector3.UP, facing)
	cart.freeze = true
	cart.crashed.connect(_on_hit)
	add_child(cart)


## Only the host decides who picks up what.
func _prepare_scavenge() -> void:
	scavenge = Scavenge.new(crowd, LootList.new(self))
	scavenge.finished.connect(func() -> void: finish(true))
	add_child(scavenge)


func _enter(next: Phase) -> void:
	phase = next
	clock = 0.0


func _physics_process(delta: float) -> void:
	clock += delta
	if phase not in [Phase.RIDE, Phase.CRASH]:
		return
	player_pilot.drive(player)
	if passenger_pilot:
		passenger_pilot.drive(player)
	rival_pilot.drive(rival)
	if phase == Phase.RIDE and (clock > RIDE_LIMIT * Hill.level.length or _is_stuck(delta)):
		_end_without_crash()
	elif phase == Phase.CRASH and clock > CRASH_TIME:
		start_scavenge()


## Both carts came to a stop without meeting.
func _is_stuck(delta: float) -> bool:
	var is_still := maxf(player.linear_velocity.length(), rival.linear_velocity.length()) < STILL
	_still_for = _still_for + delta if is_still else 0.0
	return _still_for > PATIENCE


## The road can throw someone off too, and that counts like a crash.
func _end_without_crash() -> void:
	if player.has_little_guy() and rival.has_little_guy():
		decided.emit(false)
		finish(false)
	else:
		start_scavenge()


## From here on nothing changes who won.
func start_scavenge() -> void:
	_enter(Phase.SCAVENGE)
	player.park()
	rival.park()
	if scavenge:
		scavenge.start(scavenge_time, feet)
	decided.emit(true)


func finish(crashed: bool) -> void:
	_enter(Phase.RESULT)
	finished.emit(crashed)


func _on_hit(at: Vector3, strength: float) -> void:
	if phase == Phase.RIDE and strength >= REAL_CRASH:
		_enter(Phase.CRASH)
		crash_started.emit(at)
