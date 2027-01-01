class_name Wardrobe
extends RefCounted
## Your vanity items, what you wear, and your fortune teller tokens. They belong to you and not to
## a saved game, so they stay through New Game and whoever hosts. See WardrobeFile.

## You got something, or changed clothes.
signal changed

## The one of this computer.
static var mine: Wardrobe = WardrobeFile.read()

var tokens := 0
## {item: true}
var owned := {}
## {slot: item}, see Vanity.Slot.
var wearing := {}
## Prizes since the last new item. See Prize.
var misses := 0


## For taking out a rival's Little Guy.
func earn_token() -> void:
	tokens += 1
	_save()


## Pays for one prize and takes it home. Cash and materials still have to go to the team.
## Returns null without a token.
func play(rng: RandomNumberGenerator) -> Prize:
	if tokens < 1:
		return null
	var prize := Prize.draw(self, rng)
	tokens -= 1
	misses = 0 if prize.is_new() else misses + 1
	if prize.is_new():
		owned[prize.item] = true
	_save()
	return prize


## For beating the game.
func earn_trophies() -> void:
	for item: String in Vanity.trophies():
		owned[item] = true
	_save()


## Puts on all your trophies. What you wear in another place stays.
func wear_trophies() -> void:
	for item: String in Vanity.trophies():
		if owned.has(item):
			wearing[Vanity.slot(item)] = item
	_save()


## Puts it on, or takes it off when you already wear it.
func toggle(item: String) -> void:
	if not owned.has(item):
		return
	var slot := Vanity.slot(item)
	if wearing.get(slot, "") == item:
		wearing.erase(slot)
	else:
		wearing[slot] = item
	_save()


## What the fortune teller still has for you.
func missing() -> Array:
	return Vanity.prizes().filter(func(item: String) -> bool: return not owned.has(item))


func pack() -> Dictionary:
	return {tokens = tokens, owned = owned.keys(), wearing = wearing.values(), misses = misses}


## Items that this version of the game doesn't have are left out.
func unpack(from: Variant) -> void:
	if from is not Dictionary:
		return
	tokens = _count(from.get("tokens"))
	misses = _count(from.get("misses"))
	owned.clear()
	for item: Variant in _list(from.get("owned")):
		if Vanity.has(item):
			owned[item] = true
	wearing.clear()
	for item: Variant in _list(from.get("wearing")):
		if Vanity.has(item) and owned.has(item):
			wearing[Vanity.slot(item)] = item


func _save() -> void:
	WardrobeFile.save(self)
	changed.emit()


func _count(value: Variant) -> int:
	return maxi(value, 0) if value is int else 0


func _list(value: Variant) -> Array:
	return value if value is Array else []
