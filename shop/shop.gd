class_name Shop
extends RefCounted
## What your team owns and what the stand asks for things. The host has the real one, and a
## friend's computer gets a copy.
##
## You pay when a part goes on the cart, not when you take it from the stand. So carrying it
## around, changing your mind or losing the connection never costs anything.

## The cash is enough for a first step or two, so there is something to choose right away.
const START := {"cash": 30, "wood": 14, "metal": 10}
## The share of the price you pay for a special buy.
const ON_SALE := 0.5
## How many special buys there are.
const SPECIALS := 2

var pile := START.duplicate()
## Parts you paid cash for, as {name: true}. From then on they are for sale for materials.
var unlocked := {}
## Perfect parts you carried home, and the free one that comes with unlocking, as
## {name: how many}. Each can be used once, even when that kind of part is still locked.
var spares := {}
## Names of the special buys until the next run.
var specials: Array[String] = []


## Picks new special buys: things you unlocked, for fewer materials, and next steps, for less cash.
func restock(rng: RandomNumberGenerator) -> void:
	specials.clear()
	var choice := PartLibrary.for_building().filter(func(type: String) -> bool:
		return _can_be_special(type))
	for i in mini(SPECIALS, choice.size()):
		specials.append(choice.pop_at(rng.randi() % choice.size()))


func is_unlocked(type: String) -> bool:
	return PartLibrary.find(type).unlock_price == 0 or unlocked.has(type)


## True for the next step of a branch: everything before it is unlocked.
func is_next(type: String) -> bool:
	return not is_unlocked(type) and is_unlocked(PartLibrary.find(type).comes_after)


func can_unlock(type: String) -> bool:
	return is_next(type) and Materials.can_pay(pile, unlock_price(type))


func unlock_price(type: String) -> Dictionary:
	return Materials.share({"cash": PartLibrary.find(type).unlock_price}, _sale_share(type))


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
	return is_unlocked(type) and Materials.can_pay(pile, price(type))


func take(type: String) -> void:
	Materials.pay(pile, price(type))
	if spares.get(type, 0) > 0:
		spares[type] -= 1


## What the shopkeeper gives for a part. Free parts are worth nothing to him, or they would
## never run out, and neither are those that cost next to nothing. He doesn't give more than a
## special buy costs now.
func sale_value(type: String) -> Dictionary:
	var half := Materials.share(_full_price(type), ScrapValue.PART)
	return half if Materials.total(half) < Materials.total(_full_price(type)) else {}


func sell(type: String) -> void:
	Materials.add(pile, sale_value(type))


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
		return type is String and PartLibrary.has(type) and _can_be_special(type)).slice(0, SPECIALS))


func _full_price(type: String) -> Dictionary:
	return Materials.share(PartLibrary.find(type).cost, _sale_share(type))


## Leaves out parts that this version of the game doesn't have.
func _known(parts: Dictionary) -> Dictionary:
	var known := {}
	for type: Variant in parts:
		if type is String and PartLibrary.has(type):
			known[type] = parts[type]
	return known


func _sale_share(type: String) -> float:
	return ON_SALE if type in specials else 1.0


func _can_be_special(type: String) -> bool:
	var cost: Dictionary = PartLibrary.find(type).cost
	# Half of next to nothing is no bargain.
	return Materials.total(cost) > 2 and (is_unlocked(type) or is_next(type))
