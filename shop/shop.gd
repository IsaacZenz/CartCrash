class_name Shop
extends RefCounted
## What your team owns and what the stand asks for things. The host has the real one, and a
## friend's computer gets a copy.
##
## You pay when a part goes on the cart, not when you take it from the stand. So carrying it
## around, changing your mind or losing the connection never costs anything.

## The cash is enough for a first step or two, so there is something to choose right away.
const START := {"cash": 30, "wood": 14, "metal": 10}

var pile := START.duplicate()
## Parts you paid cash for, as {name: true}. From then on they are for sale for materials.
var unlocked := {}
## Perfect parts you carried home, and the free one that comes with unlocking, as
## {name: how many}. Each can be used once, even when that kind of part is still locked.
var spares := {}
## Names of the special buys until the next run.
var specials: Array[String] = []
## The ones that are gone, as {name: true}. There is only one of each.
var sold := {}
## What is in everyone's gear slot, as {person: gear}. See GearTrade.
var gear := {}
## How often both shops bought and sold something. See Deals.
var deals := {}


func restock(rng: RandomNumberGenerator) -> void:
	specials = SpecialBuys.pick(self, rng)
	sold.clear()


func is_unlocked(type: String) -> bool:
	return PartLibrary.find(type).unlock_price == 0 or unlocked.has(type)


## True for the next step of a branch: everything before it is unlocked.
func is_next(type: String) -> bool:
	var before := PartLibrary.find(type).comes_after
	return not is_unlocked(type) and (before == "" or is_unlocked(before))


func can_unlock(type: String) -> bool:
	return is_next(type) and Materials.can_pay(pile, unlock_price(type))


func unlock_price(type: String) -> Dictionary:
	return {"cash": PartLibrary.find(type).unlock_price}


## The first one comes for free, except for what a cart has only one of. Nobody would ever pay.
func unlock(type: String) -> void:
	Materials.pay(pile, unlock_price(type))
	unlocked[type] = true
	if not PartLibrary.find(type).is_one_per_cart():
		spares[type] = spares.get(type, 0) + 1


## What the next one costs. A free one goes first, then the special buy.
func price(type: String) -> Dictionary:
	if spares.get(type, 0) > 0:
		return {}
	return special_price(type) if is_special(type) else _full_price(type)


func special_price(type: String) -> Dictionary:
	return Materials.share(_full_price(type), SpecialBuys.ON_SALE)


## True when the next one you take is a special buy. That works for locked parts too.
func is_special(type: String) -> bool:
	return type in specials and not sold.has(type) and spares.get(type, 0) == 0


func can_take(type: String) -> bool:
	var is_for_sale: bool = is_unlocked(type) or is_special(type) or spares.get(type, 0) > 0
	return is_for_sale and Materials.can_pay(pile, price(type))


func take(type: String) -> void:
	Materials.pay(pile, price(type))
	if spares.get(type, 0) > 0:
		spares[type] -= 1
	elif is_special(type):
		sold[type] = true


## What the shopkeeper gives for a part. Free parts are worth nothing to him, or they would
## never run out, and neither are those that cost next to nothing.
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


func lose_cash(amount: int) -> void:
	pile.cash = maxi(pile.get("cash", 0) - amount, 0)


func pack() -> Dictionary:
	var all := {pile = pile, unlocked = unlocked, spares = spares, specials = specials, sold = sold,
		gear = gear, deals = deals}
	return all.duplicate(true)


## Leaves everything as it was when `from` isn't something that pack() made.
func unpack(from: Variant) -> void:
	if from is not Dictionary or not Materials.is_amount(from.get("pile")):
		return
	# Saves from before 0.8.0 have nothing about unlocking, and before 0.15.0 nothing was sold out.
	from = {unlocked = {}, sold = {}}.merged(from, true)
	if from.get("specials") is not Array:
		return
	if not [from.unlocked, from.get("spares"), from.sold].all(func(value: Variant) -> bool: return value is Dictionary):
		return
	pile = from.pile.duplicate()
	unlocked = _known(from.unlocked)
	for type: String in unlocked.keys():
		# The first step of a branch wasn't always locked.
		for step in Branches.before(type).filter(func(step: String) -> bool: return not is_unlocked(step)):
			unlocked[step] = true
	spares = _known(from.spares)
	sold = _known(from.sold)
	gear = GearTrade.known(from.get("gear"))
	deals = from.deals.duplicate() if from.get("deals") is Dictionary else {}
	specials.assign(from.specials.filter(func(type: Variant) -> bool:
		return type is String and PartLibrary.has(type) and SpecialBuys.can_be(type)).slice(0, SpecialBuys.COUNT))


func _full_price(type: String) -> Dictionary:
	return Dictionary(PartLibrary.find(type).cost)


## Leaves out parts that this version of the game doesn't have.
func _known(parts: Dictionary) -> Dictionary:
	var known := {}
	for type: Variant in parts:
		if type is String and PartLibrary.has(type):
			known[type] = parts[type]
	return known
