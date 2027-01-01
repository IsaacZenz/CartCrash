class_name CartBook
## Every rival cart, by the place where you meet it. Each place has its own four, and its boss.

const BOSS := "boss"
const PLACES := {
	"valley": ValleyCarts.CARTS, "farmland": FarmlandCarts.CARTS, "city": CityCarts.CARTS,
	"desert": DesertCarts.CARTS, "winter": WinterCarts.CARTS, "jungle": JungleCarts.CARTS,
	"spaceship": SpaceshipCarts.CARTS,
}


## The carts of this level's place, without its boss.
static func names_in(level: Level) -> Array:
	return _place(level).keys().filter(func(title: String) -> bool: return title != BOSS)


## The place a cart is from, or "".
static func home_of(title: String) -> String:
	for place: String in PLACES:
		if title in PLACES[place] and title != BOSS:
			return place
	return ""


## Who comes next. The first place has an order, from easy to hard. After that it is a surprise, but
## nobody comes twice before you `met` them all. Whoever it is gets added to those.
static func pick(rng: RandomNumberGenerator, level: Level, met: Array[String]) -> String:
	if level.is_boss:
		return BOSS
	var names := names_in(level)
	if level.number < Level.RIVALS_EACH:
		return names[maxi(level.step - 1, 0)]
	var fresh := names.filter(func(title: String) -> bool: return title not in met)
	if fresh.is_empty():
		for title: String in names:
			met.erase(title)
		fresh = names
	met.append(fresh[rng.randi() % fresh.size()])
	return met[-1]


static func find(title: String, level: Level) -> Dictionary:
	var home := home_of(title)
	return PLACES[home][title] if home else _place(level)[BOSS]


static func _place(level: Level) -> Dictionary:
	return PLACES[Level.ORDER[level.number / Level.RIVALS_EACH % Level.ORDER.size()]]
