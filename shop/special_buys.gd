class_name SpecialBuys
## Which parts can be a special buy, and picking them.

const COUNT := 2
## The share of the materials you pay for one.
const ON_SALE := 0.5
## How many times likelier something you unlocked is than something locked.
const UNLOCKED_ODDS := 4.0


## Two different ones. A locked part can be among them, but further along a branch is rarer.
static func pick(shop: Shop, rng: RandomNumberGenerator) -> Array[String]:
	var picked: Array[String] = []
	var choice := PartLibrary.for_building().filter(can_be)
	while picked.size() < COUNT and choice:
		var odds := PackedFloat32Array(choice.map(func(type: String) -> float: return _odds(shop, type)))
		picked.append(choice.pop_at(rng.rand_weighted(odds)))
	return picked


## Cart bases always have their normal price, and half of next to nothing is no bargain.
static func can_be(type: String) -> bool:
	var def := PartLibrary.find(type)
	return not def.is_base() and Materials.total(def.cost) > 2


static func _odds(shop: Shop, type: String) -> float:
	var odds := UNLOCKED_ODDS if shop.is_unlocked(type) else 1.0
	return odds / pow(Branches.before(type).size() + 1, 2.0)
