class_name Crowd
extends Node3D
## Everyone on their feet after a crash, and the two bins. This part is the same on every
## computer. The host decides what happens in Scavenge, and a friend's computer repeats it
## through FootReplay, by calling the same functions.

signal assembled(rows: Array)
signal swung(who: int, has_club: bool)
signal bonked(at: Vector3, strength: float)
signal knocked(who: int, ragdoll: Ragdoll)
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

## People get up at least this far from each other, in metres.
const ROOM := 0.8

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
var shots := ShotField.new()
## Seconds until everyone goes back up the hill.
var time_left := 0.0
## What your team collected in this run.
var earned := {}

var _run: CrashRun
## Floppy bodies from the crash, by the part they came from.
var _thrown := {}


func _init(run: CrashRun) -> void:
	_run = run
	add_child(shots)
	for team in ["blue", "red"]:
		bins[team] = ScrapBin.new(team)
		add_child(bins[team])
	for cart: Cart in [run.player, run.rival]:
		cart.rider_lost.connect(func(_cart: Cart, _is_little: bool, ragdoll: Ragdoll) -> void:
			_thrown[ragdoll.part] = ragdoll)


## Puts everyone from the carts on their feet. Rows come from starting_rows().
func assemble(rows: Array) -> void:
	for row: Array in rows:
		var cart: Cart = [_run.player, _run.rival][row[0]]
		var part := cart.parts[row[1]]
		var missing: Array[String] = []
		missing.assign(row[4])
		var walker := Walker.new(part.team, part.type, missing)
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


## Where everyone gets up: next to the cart they sat on, or where they landed.
func starting_rows() -> Array:
	var rows := []
	var carts: Array[Cart] = [_run.player, _run.rival]
	for number in 2:
		for part in carts[number].parts.filter(func(p: CartPart) -> bool: return p.is_rider() and not p.is_little_guy()):
			var at := _beside(carts[number], carts[1 - number], part)
			var missing: Array[String] = []
			if part.type == "driver":
				missing = carts[number].arms_off
			if _thrown.has(part):
				at = _thrown[part].torso.global_position
				missing = _thrown[part].missing
			at = _make_room(at, rows)
			var yaw := atan2(at.x, at.z)
			rows.append([number, carts[number].parts.find(part), Hill.on_ground(at.x, at.z), yaw, missing.duplicate()])
	return rows


func find(team: String, type: String) -> Walker:
	for walker in walkers:
		if walker.team == team and walker.type == type:
			return walker
	return null


func swing(who: int, has_club: bool) -> void:
	walkers[who].body.swing(has_club)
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
		carried.emit(who, things)


## Knocks someone off their feet. Returns their floppy body.
func knock(who: int, velocity: Vector3) -> Ragdoll:
	var walker := walkers[who]
	var ragdoll := Ragdoll.new(walker.def, walker.team, false, walker.missing)
	_run.add_child(ragdoll)
	ragdoll.throw(walker.global_transform, velocity)
	var places := walker.body.places()
	for piece: String in places:
		places[piece] = walker.global_transform * places[piece]
	ragdoll.take_pose(places)
	ragdoll.arm(walker.weapon)
	walker.go_down()
	fallen[who] = ragdoll
	knocked.emit(who, ragdoll)
	return ragdoll


func rise(who: int, at: Vector3, yaw: float) -> void:
	walkers[who].lose(fallen[who].missing)
	walkers[who].get_up(at, yaw, fallen[who].lying())
	fallen[who].stand_up()
	got_up.emit(who, at, yaw)


func bank(team: String, bodies: Array, amount: Dictionary, perfect: String) -> void:
	for body: RigidBody3D in bodies:
		Loot.vanish(body)
	if team == "blue":
		Materials.add(earned, amount)
	banked.emit(team, bodies, amount, perfect)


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


## Moves back along the road until nobody else gets up in the same place.
func _make_room(at: Vector3, rows: Array) -> Vector3:
	while rows.any(func(row: Array) -> bool: return Vector2(row[2].x - at.x, row[2].z - at.z).length() < ROOM):
		at.z += signf(at.z if at.z else 1.0) * ROOM / 2.0
	return at


## On the side of the cart that is further from the other one.
func _beside(cart: Cart, other: Cart, part: CartPart) -> Vector3:
	var spots: Array[Vector3] = []
	for x: float in [-2.1, 2.1]:
		spots.append(cart.to_global(Vector3(x, 0, part.at.z)))
	spots.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return a.distance_to(other.global_position) > b.distance_to(other.global_position))
	return spots[0]
