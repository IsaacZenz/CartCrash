class_name Prize
extends RefCounted
## One thing that comes out of the fortune teller: a vanity item, or cash or materials for the team.

## How often it is a vanity item.
const ITEM_ODDS := 0.4
## After this many prizes in a row without a new item, the next one is always new.
const MOST_MISSES := 3
## How many tickets each rarity has in the draw.
const TICKETS := {Vanity.Rarity.COMMON: 6, Vanity.Rarity.RARE: 3, Vanity.Rarity.LEGENDARY: 1}
## What you get for an item you already have.
const DOUBLE := {Vanity.Rarity.COMMON: 25, Vanity.Rarity.RARE: 40, Vanity.Rarity.LEGENDARY: 80}
## The least and the most of each: cash comes in fives, and as often as all materials together.
const CASH := [6, 14]
const MATERIALS := {"wood": [8, 14], "metal": [8, 14], "electrical": [3, 6], "bone": [3, 5]}

## Empty for cash or materials.
var item := ""
## You already had it, so it turned into cash.
var is_double := false
## For your team. See Materials.
var amount := {}


static func draw(wardrobe: Wardrobe, rng: RandomNumberGenerator) -> Prize:
	var prize := Prize.new()
	var unseen := wardrobe.missing()
	if wardrobe.misses >= MOST_MISSES and unseen:
		prize.item = _pick(unseen, rng)
	elif rng.randf() < ITEM_ODDS:
		prize.item = _pick(Vanity.prizes(), rng)
		if wardrobe.owned.has(prize.item):
			prize.is_double = true
			prize.amount = {"cash": DOUBLE[Vanity.rarity(prize.item)]}
	elif rng.randf() < 0.5:
		prize.amount = {"cash": rng.randi_range(CASH[0], CASH[1]) * 5}
	else:
		var kind: String = MATERIALS.keys()[rng.randi() % MATERIALS.size()]
		prize.amount = {kind: rng.randi_range(MATERIALS[kind][0], MATERIALS[kind][1])}
	return prize


## Whether a friend's computer can really have drawn this.
static func is_possible(some: Variant) -> bool:
	return Materials.is_amount(some) and some.size() == 1 and Materials.total(some) <= DOUBLE.values().max()


func is_new() -> bool:
	return item != "" and not is_double


## What the booth says about it.
func words() -> String:
	if is_new():
		return "%s! It's %s, and yours forever" % [Vanity.title(item), Vanity.RARITY_NAMES[Vanity.rarity(item)]]
	if is_double:
		return "%s, but you have that one. Have $%d instead" % [Vanity.title(item), amount.cash]
	return "%s for the team" % Materials.words(amount)


static func _pick(items: Array, rng: RandomNumberGenerator) -> String:
	var hat: Array[String] = []
	for each: String in items:
		for i: int in TICKETS[Vanity.rarity(each)]:
			hat.append(each)
	return hat[rng.randi() % hat.size()]
