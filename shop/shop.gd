class_name Shop
extends RefCounted
## What your team owns and what the stand asks for things. The host has the real one, and a
## friend's computer gets a copy.
##
## You pay when a part goes on the cart, not when you take it from the stand. So carrying it
## around, changing your mind or losing the connection never costs anything.

const START := {"wood": 14, "metal": 10}
## The share of the price you pay for a clearance special.
const CLEARANCE := 0.5
## How many odd things and how many ordinary things are on clearance.
const ODD_SPECIALS := 2
const PLAIN_SPECIALS := 1

var pile := START.duplicate()
## Parts you paid cash for, as {name: true}. From then on they are for sale for materials.
var unlocked := {}
## Perfect parts you carried home, and the free one that comes with unlocking, as
## {name: how many}. Each can be used once, even when that kind of part is still locked.
var spares := {}
## Names of the parts on clearance until the next run.
var specials: Array[String] = []


## Puts new things on clearance.
func restock(rng: RandomNumberGenerator) -> void:
	specials.clear()
	var odd: Array[String] = []
	var plain: Array[String] = []
	for type in PartLibrary.for_building():
		var def := PartLibrary.find(type)
		if def.family == PartDef.Family.JUNK:
			odd.append(type)
		elif not def.cost.is_empty() and is_unlocked(type):
			plain.append(type)
	_pick(odd, ODD_SPECIALS, rng)
	_pick(plain, PLAIN_SPECIALS, rng)


## Junk only turns up on clearance. Everything else is always there.
func is_in_stock(type: String) -> bool:
	return PartLibrary.find(type).family != PartDef.Family.JUNK or type in specials or spares.get(type, 0) > 0


func is_unlocked(type: String) -> bool:
	return PartLibrary.find(type).unlock_price == 0 or unlocked.has(type)


## True for the next step of a branch: everything before it is unlocked.
func is_next(type: String) -> bool:
	return not is_unlocked(type) and is_unlocked(PartLibrary.find(type).comes_after)


func can_unlock(type: String) -> bool:
	return is_next(type) and Materials.can_pay(pile, unlock_price(type))


func unlock_price(type: String) -> Dictionary:
	return {"cash": PartLibrary.find(type).unlock_price}


## The first one comes for free.
func unlock(type: String) -> void:
	Materials.pay(pile, unlock_price(type))
	unlocked[type] = true
	spares[type] = spares.get(type, 0) + 1


func price(type: String) -> Dictionary:
	return {} if spares.get(type, 0) > 0 else _full_price(type)


func can_take(type: String) -> bool:
	if spares.get(type, 0) > 0:
		return true
	return is_in_stock(type) and is_unlocked(type) and Materials.can_pay(pile, price(type))


func take(type: String) -> void:
	Materials.pay(pile, price(type))
	if spares.get(type, 0) > 0:
		spares[type] -= 1


## Throwing a part away gives back its scrap. Free parts give nothing, or they would never
## run out.
func scrap(type: String) -> void:
	var def := PartLibrary.find(type)
	if not def.cost.is_empty():
		var is_special := type in specials
		Materials.add(pile, Materials.share(_full_price(type), ScrapValue.PART) if is_special else ScrapValue.of_part(def))


## Something reached your bin, or you won.
func earn(amount: Dictionary, perfect: String) -> void:
	Materials.add(pile, amount)
	if perfect:
		spares[perfect] = spares.get(perfect, 0) + 1


func pack() -> Dictionary:
	var all := {pile = pile, unlocked = unlocked, spares = spares, specials = specials}
	return all.duplicate(true)


## Leaves everything as it was when `from` isn't something that pack() made.
func unpack(from: Variant) -> void:
	if from is not Dictionary or not Materials.is_amount(from.get("pile")):
		return
	# Saves from before 0.8.0 have nothing about unlocking.
	from = {unlocked = {}}.merged(from, true)
	if from.unlocked is not Dictionary or from.get("spares") is not Dictionary or from.get("specials") is not Array:
		return
	pile = from.pile.duplicate()
	unlocked = _known(from.unlocked)
	spares = _known(from.spares)
	specials.assign(from.specials.filter(func(type: Variant) -> bool:
		return type is String and PartLibrary.has(type) and is_unlocked(type)))


func _full_price(type: String) -> Dictionary:
	return Materials.share(PartLibrary.find(type).cost, CLEARANCE if type in specials else 1.0)


## Leaves out parts that this version of the game doesn't have.
func _known(parts: Dictionary) -> Dictionary:
	var known := {}
	for type: Variant in parts:
		if type is String and PartLibrary.has(type):
			known[type] = parts[type]
	return known


func _pick(from: Array[String], count: int, rng: RandomNumberGenerator) -> void:
	for i in mini(count, from.size()):
		specials.append(from.pop_at(rng.randi() % from.size()))
