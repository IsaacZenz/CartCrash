class_name LootList
extends RefCounted
## Keeps track of everything that came loose in a run and can be picked up. Only the host
## has one.

## This piece came off without a scratch.
signal perfect_found(chunk: Debris)

## How often a part that breaks off alone is still perfect.
const PERFECT_CHANCE := 0.12

var all: Array[Loot] = []

var _run: CrashRun


func _init(run: CrashRun) -> void:
	_run = run
	run.cargo.opened.connect(func(_number: int, _looks: Array[int], pieces: Array[LooseScrap]) -> void:
		pieces.map(_add_scrap))
	run.purse.spilled.connect(func(_at: Vector3, _amount: int, wads: Array[LooseScrap]) -> void:
		wads.map(_add_scrap))
	for cart: Cart in [run.blue, run.red]:
		cart.chunk_lost.connect(_add_chunk)
		cart.arm_torn.connect(func(arm: LooseArm) -> void: add_limb(arm, "arm_" + arm.side))
		cart.rider_lost.connect(func(_cart: Cart, _is_little: bool, ragdoll: Ragdoll) -> void: watch(ragdoll))


## A floppy body may lose limbs later on.
func watch(ragdoll: Ragdoll) -> void:
	ragdoll.limb_popped.connect(func(_at: Vector3, limb: String) -> void: add_limb(ragdoll, limb))


func add_limb(body: LimpBody, limb: String) -> void:
	var bodies: Array[RigidBody3D] = [body.pieces[limb], body.pieces[Limbs.ENDS[limb]]]
	all.append(Loot.new(Loot.Kind.LIMB, bodies, ScrapValue.LIMB, "arm" if limb.begins_with("arm") else "leg"))


## The free thing nearest to a spot that `suits` agrees with, or null.
func nearest(to: Vector3, reach: float, suits: Callable) -> Loot:
	var best: Loot = null
	for loot in all:
		if loot.is_free() and loot.at().distance_to(to) < reach and suits.call(loot):
			best = loot
			reach = loot.at().distance_to(to)
	return best


## What a knocked-out rival lost. See Spoils.
func add_spoils(_who: int, things: Array[LooseScrap]) -> void:
	for thing in things:
		if thing is DroppedWeapon:
			all.append(Loot.new(Loot.Kind.WEAPON, [thing], {}, thing.title))
			all[-1].weapon = thing.weapon
		else:
			_add_scrap(thing)


func _add_scrap(piece: LooseScrap) -> void:
	all.append(Loot.new(Loot.Kind.SMALL, [piece], piece.worth, piece.title))


func _add_chunk(chunk: Debris) -> void:
	var first: PartDef = chunk.pieces[0].part.def
	var loot := Loot.new(Loot.Kind.BIG, [chunk], ScrapValue.of_chunk(chunk), first.name_shown())
	all.append(loot)
	if chunk.pieces.size() > 1:
		loot.title += " and more"
	elif not first.cost.is_empty() and not first.is_base() and _run.luck.randf() < PERFECT_CHANCE:
		loot.perfect = chunk.pieces[0].part.type
		loot.title = "perfect " + loot.title
		# Later, so that everyone who numbers things has seen the piece first.
		perfect_found.emit.call_deferred(chunk)
