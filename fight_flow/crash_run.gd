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
var blue: Cart
var red: Cart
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
## Who steers each cart, by team: someone at this computer, or the computer itself. May be null.
var pilots := {Teams.BLUE: null, Teams.RED: null}
## The friends on each cart, also when one of them drives. Null when there are none.
var helpers := {Teams.BLUE: null, Teams.RED: null}
## The seat this computer plays. See Crew.SEATS.
var my_seat := "driver"
## The FootInput of everyone a person plays, by team and then by seat.
var feet := {Teams.BLUE: {}, Teams.RED: {}}

## When each team's Little Guy came off, by team. See CartRiders.when_off().
var fell := {}

var _still_for := 0.0


func _init(from: RunSetup) -> void:
	setup = from
	# Steering has to be decided before the carts move in the same step.
	process_physics_priority = -2
	Crew.casts = setup.casts.duplicate()
	Crew.gear = setup.gear.duplicate(true)
	Crew.rivals = setup.rivals
	# Everything below needs the ground to stand on.
	Hill.use(Level.new(setup.beaten), not setup.versus.is_empty())
	blue = Cart.new(setup.blue_plan, Teams.BLUE, Teams.BLUE_TRIM)
	red = Cart.new(setup.red_plan, Teams.RED, Teams.RED_TRIM)
	if Crew.is_computer(Teams.RED):
		red.driver_skill = RivalCarts.DRIVER_SKILL
	_place(blue, setup.blue_plan, 0.0, Hill.start_z(), 0.0)
	_place(red, setup.red_plan, setup.red_x, -Hill.start_z(), PI)
	cargo = SupplyCrates.new(self, setup.cargo_seed) if setup.versus else CargoLoad.new(
		red, setup.cargo_size, setup.cargo_seed)
	cargo.electrical = setup.electrical
	purse = Purse.new(self)
	coop = Coop.new(self)
	guns = Guns.new([blue, red])
	course = Course.new(self, Hill.level)
	crowd = Crowd.new(self)
	for thing: Node in [purse, coop, guns, course, crowd]:
		add_child(thing)
	_prepare_scavenge()


func start_ride() -> void:
	_enter(Phase.RIDE)
	for cart: Cart in [blue, red]:
		cart.freeze = false
		cart.launch(START_SPEED)
	started.emit()


## The cart of whoever sits at this computer.
func mine() -> Cart:
	return cart_of(Teams.mine)


func theirs() -> Cart:
	return cart_of(Teams.other(Teams.mine))


func cart_of(team: String) -> Cart:
	return blue if team == Teams.BLUE else red


## Someone fires something on their cart. False when that does nothing. `who` is their seat, from Crew.SEATS.
func fire(team: String, who: String, number: int) -> bool:
	var cart := cart_of(team)
	var all := cart.triggers.all()
	var is_on := phase in [Phase.RIDE, Phase.CRASH] and number > 0 and number <= all.size()
	return is_on and cart.triggers.who_fires(all[number - 1]) == who and cart.triggers.pull(number)


## Whether your side won.
func is_won() -> bool:
	return Standings.winner(self) == Teams.mine


func _place(cart: Cart, plan: Array[PlannedPart], x: float, z: float, facing: float) -> void:
	cart.position = Vector3(x, Hill.height(x, z) + DROP - CartCheck.of(plan).lowest, z)
	cart.basis = Basis(Vector3.RIGHT, Hill.slope(x, z)) * Basis(Vector3.UP, facing)
	cart.freeze = true
	cart.crashed.connect(_on_hit)
	cart.rider_lost.connect(func(_cart: Cart, is_little_guy: bool, ragdoll: Ragdoll) -> void:
		if is_little_guy:
			fell[ragdoll.part.team] = cart.riders.when_off(ragdoll.part))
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
	for team: String in pilots:
		for pilot: Pilot in [pilots[team], helpers[team]]:
			if pilot:
				pilot.drive(cart_of(team))
	if phase == Phase.RIDE and (clock > RIDE_LIMIT * Hill.level.length or _is_stuck(delta)):
		_end_without_crash()
	elif phase == Phase.CRASH and clock > CRASH_TIME:
		start_scavenge()


## Both carts came to a stop without meeting.
func _is_stuck(delta: float) -> bool:
	var is_still := maxf(blue.linear_velocity.length(), red.linear_velocity.length()) < STILL
	_still_for = _still_for + delta if is_still else 0.0
	return _still_for > PATIENCE


## The road can throw someone off too, and that counts like a crash.
func _end_without_crash() -> void:
	if blue.has_little_guy() and red.has_little_guy():
		decided.emit(false)
		finish(false)
	else:
		start_scavenge()


## From here on nothing changes who won.
func start_scavenge() -> void:
	blue.park()
	red.park()
	_enter(Phase.SCAVENGE)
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
