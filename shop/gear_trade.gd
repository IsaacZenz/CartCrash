class_name GearTrade
## Buying and selling at the gear shop. Everyone has one slot, and it belongs to the person they play,
## so it is still theirs when friends join in another order. To get something else, you first have to
## sell what you have, for less than it cost.

## The share of the price you get back.
const BACK := 0.5


## Why this person can't buy this, or "" if they can.
static func problem(shop: Shop, gear: String, person: String) -> String:
	if shop.gear.has(person):
		return "Sell yours first" if shop.gear[person] != gear else "This one is yours"
	if not Materials.can_pay(shop.pile, price(gear)):
		return "Not enough cash"
	return ""


static func price(gear: String) -> Dictionary:
	return {"cash": GearLibrary.find(gear).price}


static func worth(gear: String) -> Dictionary:
	return {"cash": floori(GearLibrary.find(gear).price * BACK)}


## Returns false when it can't be done.
static func buy(shop: Shop, gear: String, person: String) -> bool:
	if not GearLibrary.has(gear) or not Crew.PLAYABLE.has(person) or problem(shop, gear, person):
		return false
	Materials.pay(shop.pile, price(gear))
	shop.gear[person] = gear
	return true


static func sell(shop: Shop, person: String) -> bool:
	if not shop.gear.has(person):
		return false
	Materials.add(shop.pile, worth(shop.gear[person]))
	shop.gear.erase(person)
	return true


## Nobody may spend a friend's slot, or sell the cart in their name. The last word of these edits is
## who it is about.
static func is_for_someone_else(edit: Array, person: String) -> bool:
	return edit.size() > 1 and edit[0] in ["buy_gear", "sell_gear", "sell_all"] and edit[-1] != person


## {seat: gear}, for the people who are playing now. See Crew.gear.
static func by_seat(shop: Shop, cast: Array[String]) -> Dictionary:
	var found := {}
	for number in cast.size():
		if shop.gear.has(cast[number]):
			found[Crew.SEATS[number]] = shop.gear[cast[number]]
	return found


## Leaves out people and gear that this version of the game doesn't have.
static func known(slots: Variant) -> Dictionary:
	var found := {}
	if slots is Dictionary:
		for person: Variant in slots:
			if Crew.PLAYABLE.has(person) and GearLibrary.has(slots[person]):
				found[person] = slots[person]
	return found
