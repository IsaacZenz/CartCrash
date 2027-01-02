class_name Crowd
extends Node3D
## Everyone on their feet after a crash, and the two bins. This part is the same on every
## computer. The host decides what happens in Scavenge, and a friend's computer repeats it
## through FootReplay, by calling the same functions.

signal assembled(rows: Array)
signal swung(who: int, has_club: bool)
signal bonked(at: Vector3, strength: float)
signal knocked(who: int, ragdoll: Ragdoll)
signal hat_lost(who: int)
signal got_up(who: int, at: Vector3, yaw: float)
signal grabbed(at: Vector3)
## See WalkPose.Hold.
signal held(who: int, how: WalkPose.Hold)
## Each thing is what Loot.label() says about it, in the order of Limbs.grips().
signal carried(who: int, things: Array)
## `amount` went into a team's bin. `perfect` is a part to use again, or "".
signal banked(team: String, bodies: Array, amount: Dictionary, perfect: String)
## Someone's gear did something, such as "honk". GearEvents shows it.
signal geared(who: int, what: String)
signal hinted(who: int, words: String)

var walkers: Array[Walker] = []
## The last floppy body of each walker, or null.
var fallen: Array[Ragdoll] = []
## What each walker can do right now, in words.
var hints: Array[String] = []
## What each walker carries. See `carried`.
var loads: Array[Array] = []
## The crossbow bolt of each walker, or null.
var bolts: Array[Bolt] = []
var bins := {}
## What flies through the air.
var shots: ShotField
## What knocked-out rivals lose.
var spoils := Spoils.new()
## What only this run has.
var context: RunContext
## The dice of the run.
var luck: Luck
## Seconds until everyone goes back up the hill.
var time_left := 0.0
## What each team collected in this run.
var earned := {Teams.BLUE: {}, Teams.RED: {}}

var _run: CrashRun
## Floppy bodies from the crash, by the part they came from.
var _thrown := {}


func _init(run: CrashRun) -> void:
	_run = run
	context = run.context
	luck = run.luck
	shots = ShotField.new(context.ground)
	spoils.luck = luck
	add_child(shots)
	add_child(spoils)
	for team in [Teams.BLUE, Teams.RED]:
		bins[team] = ScrapBin.new(team, context.ground)
		add_child(bins[team])
	for cart: Cart in [run.blue, run.red]:
		cart.rider_lost.connect(func(_cart: Cart, _is_little: bool, ragdoll: Ragdoll) -> void:
			_thrown[ragdoll.part] = ragdoll)


## Puts everyone from the carts on their feet. Rows come from starting_rows().
func assemble(rows: Array) -> void:
	for row: Array in rows:
		var cart: Cart = [_run.blue, _run.red][row[0]]
		var part := cart.parts[row[1]]
		var missing: Array[String] = []
		missing.assign(row[4])
		var walker := Walker.new(part.team, part.type, missing, context)
		add_child(walker)
		walkers.append(walker)
		fallen.append(_thrown.get(part))
		hints.append("")
		loads.append([])
		bolts.append(GearEvents.equip(walker, self))
		walker.position = row[2]
		walker.rotation.y = row[3]
		_leave_wreck(walker, part)
	for bin: ScrapBin in bins.values():
		bin.show_sign()
	assembled.emit(rows)


func starting_rows() -> Array:
	return StartingSpots.rows([_run.blue, _run.red], _thrown)


func find(team: String, type: String) -> Walker:
	for walker in walkers:
		if walker.team == team and walker.type == type:
			return walker
	return null


func swing(who: int, has_club: bool) -> void:
	walkers[who].body.swing(has_club)
	Mercy.stop(walkers[who])
	swung.emit(who, has_club)


func bonk(at: Vector3, strength: float) -> void:
	bonked.emit(at, strength)


func grab(at: Vector3) -> void:
	grabbed.emit(at)


func use_gear(who: int, what: String) -> void:
	GearEvents.show(walkers[who], bolts[who], what)
	geared.emit(who, what)


func hold(who: int, how: WalkPose.Hold) -> void:
	var pose := walkers[who].body.pose
	if pose.hold != how:
		pose.hold = how
		held.emit(who, how)


func carry(who: int, things: Array) -> void:
	if loads[who] != things:
		loads[who] = things
		walkers[who].body.has_taken_weapon = things.any(func(thing: Array) -> bool: return thing[3])
		GearEvents.carry(walkers[who], things)
		carried.emit(who, things)


## Knocks someone off their feet. Returns their floppy body.
func knock(who: int, velocity: Vector3) -> Ragdoll:
	var walker := walkers[who]
	var ragdoll := Ragdoll.new(walker.def, walker.team, false, walker.missing)
	ragdoll.luck = luck
	_run.add_child(ragdoll)
	ragdoll.throw(walker.global_transform, velocity)
	var places := walker.body.places()
	for piece: String in places:
		places[piece] = walker.global_transform * places[piece]
	ragdoll.take_pose(places)
	ragdoll.arm(walker.weapon)
	if not walker.has_hat:
		ragdoll.lose_hat()
	walker.go_down()
	fallen[who] = ragdoll
	knocked.emit(who, ragdoll)
	return ragdoll


## Their hat flies off for good, and whatever it protected them from isn't stopped any more.
func knock_hat_off(who: int) -> void:
	walkers[who].has_hat = false
	var hat := walkers[who].body.model.copy_hat()
	walkers[who].body.model.lose_hat()
	if hat:
		var lost := LostHat.new(hat)
		add_child(lost)
		lost.fly_from(walkers[who].middle() + Vector3.UP * 0.85)
	hat_lost.emit(who)


func rise(who: int, at: Vector3, yaw: float) -> void:
	walkers[who].lose(fallen[who].missing)
	walkers[who].get_up(at, yaw, fallen[who].lying())
	fallen[who].stand_up()
	if Crew.is_battle():
		Mercy.start(walkers[who])
	got_up.emit(who, at, yaw)


func bank(team: String, bodies: Array, amount: Dictionary, perfect: String) -> void:
	for body: RigidBody3D in bodies:
		Loot.vanish(body)
	Materials.add(earned[team], amount)
	banked.emit(team, bodies, amount, perfect)


## What something is worth in this team's bin. In a versus match a smaller team gets more for its scrap,
## but not for cash.
func worth_to(team: String, amount: Dictionary) -> Dictionary:
	var times: int = _run.setup.versus.get("shares", {}).get(team, 1)
	var worth := Materials.times(amount, times)
	if amount.has("cash"):
		worth.cash = amount.cash
	return worth


func hint(who: int, words: String) -> void:
	if hints[who] != words:
		hints[who] = words
		hinted.emit(who, words)


func _leave_wreck(walker: Walker, part: CartPart) -> void:
	if _thrown.has(part):
		walker.get_up(walker.position, walker.rotation.y, _thrown[part].lying())
		_thrown[part].stand_up()
	else:
		part.visual.visible = false
