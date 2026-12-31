class_name CrashRun
extends Node3D
## One trip down the hill: two carts, one crash. Everything that belongs to the run is a
## child of this node, so removing it cleans up the whole mess.

signal started
signal crash_started(at: Vector3)
signal finished(crashed: bool)

enum Phase { READY, RIDE, CRASH, RESULT }

const START_Z := 84.0
const START_SPEED := 6.0
const PLAYER_TRIM := Color("a8713f")
const RIVAL_TRIM := Color("7d6f78")
## A cart starts with its lowest point this far above the road.
const DROP := 0.13
const RIDE_LIMIT := 16.0
const CRASH_TIME := 5.5
## A softer touch than this (m/s) doesn't count as the crash.
const REAL_CRASH := 2.0

var phase := Phase.READY
## Seconds since this phase began.
var clock := 0.0
var player: Cart
var rival: Cart
## Scrap the rival is carrying.
var cargo: CargoLoad
## What this run was built from.
var setup: RunSetup
var player_pilot: Pilot
## Whoever sits beside the driver. Null when nobody does.
var passenger_pilot: Pilot
var rival_pilot: Pilot


func _init(from: RunSetup) -> void:
	setup = from
	# Steering has to be decided before the carts move in the same step.
	process_physics_priority = -2
	player = Cart.new(setup.player_plan, "blue", PLAYER_TRIM)
	rival = Cart.new(setup.rival_plan, "red", RIVAL_TRIM)
	_place(player, setup.player_plan, 0.0, START_Z, 0.0)
	_place(rival, setup.rival_plan, setup.rival_x, -START_Z, PI)
	cargo = CargoLoad.new(rival, setup.cargo_size, setup.cargo_seed)


func start_ride() -> void:
	_enter(Phase.RIDE)
	for cart: Cart in [player, rival]:
		cart.freeze = false
		cart.launch(START_SPEED)
	started.emit()


## Losing both Little Guys in one crash counts for nobody, and is run again.
func is_won() -> bool:
	return player.has_little_guy() and not rival.has_little_guy()


## Who is still aboard and how many parts are left, in a few words.
func outcome() -> String:
	return "yours: %s %d parts, theirs: %s %d parts" % [
		"in" if player.has_little_guy() else "out", player.attached_count(),
		"in" if rival.has_little_guy() else "out", rival.attached_count()]


func _place(cart: Cart, plan: Array[PlannedPart], x: float, z: float, facing: float) -> void:
	cart.position = Vector3(x, Hill.height(x, z) + DROP - CartCheck.of(plan).lowest, z)
	cart.basis = Basis(Vector3.RIGHT, Hill.slope(x, z)) * Basis(Vector3.UP, facing)
	cart.freeze = true
	cart.crashed.connect(_on_hit)
	add_child(cart)


func _enter(next: Phase) -> void:
	phase = next
	clock = 0.0


func _physics_process(delta: float) -> void:
	clock += delta
	if phase == Phase.READY or phase == Phase.RESULT:
		return
	player_pilot.drive(player)
	if passenger_pilot:
		passenger_pilot.drive(player)
	rival_pilot.drive(rival)
	if phase == Phase.RIDE and clock > RIDE_LIMIT:
		finish(false)
	elif phase == Phase.CRASH and clock > CRASH_TIME:
		finish(true)


func finish(crashed: bool) -> void:
	_enter(Phase.RESULT)
	finished.emit(crashed)


func _on_hit(at: Vector3, strength: float) -> void:
	if phase == Phase.RIDE and strength >= REAL_CRASH:
		_enter(Phase.CRASH)
		crash_started.emit(at)
