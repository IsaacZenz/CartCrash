class_name Shop
extends RefCounted
## What your team owns and what the stand asks for things. The host has the real one, and a
## friend's computer gets a copy.
##
## You pay when a part goes on the cart, not when you take it from the stand. So carrying it
## around, changing your mind or losing the connection never costs anything.

const START := {"wood": 14, "metal": 10}
## The share of the price you pay for a clearance special, and for something you had before.
const CLEARANCE := 0.5
const AGAIN := 0.75
## How many odd things and how many ordinary things are on clearance.
const ODD_SPECIALS := 2
const PLAIN_SPECIALS := 1

var pile := START.duplicate()
## Parts you bought before, as {name: true}. They cost less from then on.
var owned := {}
## Perfect parts you carried home, as {name: how many}. They are free to use once.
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
		elif not def.cost.is_empty():
			plain.append(type)
	_pick(odd, ODD_SPECIALS, rng)
	_pick(plain, PLAIN_SPECIALS, rng)


## Junk only turns up on clearance. Everything else is always there.
func is_in_stock(type: String) -> bool:
	return PartLibrary.find(type).family != PartDef.Family.JUNK or type in specials or spares.get(type, 0) > 0


func price(type: String) -> Dictionary:
	if spares.get(type, 0) > 0:
		return {}
	var cost: Dictionary = PartLibrary.find(type).cost
	if type in specials:
		return Materials.share(cost, CLEARANCE)
	return Materials.share(cost, AGAIN if owned.has(type) else 1.0)


func can_take(type: String) -> bool:
	return is_in_stock(type) and Materials.can_pay(pile, price(type))


func take(type: String) -> void:
	Materials.pay(pile, price(type))
	if spares.get(type, 0) > 0:
		spares[type] -= 1
	elif not PartLibrary.find(type).cost.is_empty():
		owned[type] = true


## Throwing a part away gives back its scrap. Free parts give nothing, or they would never
## run out.
func scrap(type: String) -> void:
	var def := PartLibrary.find(type)
	if not def.cost.is_empty():
		Materials.add(pile, Materials.share(price(type), ScrapValue.PART) if type in specials else ScrapValue.of_part(def))


## Something reached your bin.
func earn(amount: Dictionary, perfect: String) -> void:
	Materials.add(pile, amount)
	if perfect:
		spares[perfect] = spares.get(perfect, 0) + 1


func pack() -> Dictionary:
	var all := {pile = pile, owned = owned, spares = spares, specials = specials}
	return all.duplicate(true)


## Leaves everything as it was when `from` isn't something that pack() made.
func unpack(from: Variant) -> void:
	if from is not Dictionary or not Materials.is_amount(from.get("pile")):
		return
	if from.get("owned") is not Dictionary or from.get("spares") is not Dictionary or from.get("specials") is not Array:
		return
	pile = from.pile.duplicate()
	owned = _known(from.owned)
	spares = _known(from.spares)
	specials.assign(from.specials.filter(func(type: Variant) -> bool: return type is String and PartLibrary.has(type)))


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
