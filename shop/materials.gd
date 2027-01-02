class_name Materials
## Sums with materials. An amount is a dictionary such as {"wood": 4, "metal": 2}, which is
## easy to save and to send to a friend. Cash works the same way, but only pays for unlocking.

const KINDS: Array[String] = ["cash", "wood", "metal", "electrical", "bone"]
const WORDS := {"cash": "cash", "wood": "wood", "metal": "metal", "electrical": "electrical", "bone": "bones"}
const COLORS := {
	"cash": Color("7ed67e"),
	"wood": Color("d9a066"), "metal": Color("b9c4cc"), "electrical": Color("f2c53d"), "bone": Color("f3ecd8"),
}


static func add(to: Dictionary, more: Dictionary) -> void:
	for kind: String in more:
		to[kind] = to.get(kind, 0) + more[kind]


static func can_pay(pile: Dictionary, price: Dictionary) -> bool:
	return price.keys().all(func(kind: String) -> bool: return pile.get(kind, 0) >= price[kind])


static func pay(pile: Dictionary, price: Dictionary) -> void:
	for kind: String in price:
		pile[kind] -= price[kind]


## Rounded up, so nothing that costs something ever becomes free.
static func share(amount: Dictionary, part: float) -> Dictionary:
	var less := {}
	for kind: String in amount:
		less[kind] = ceili(amount[kind] * part - 0.0001)
	return less


static func times(amount: Dictionary, count: int) -> Dictionary:
	var more := {}
	for kind: String in amount:
		more[kind] = amount[kind] * count
	return more


static func total(amount: Dictionary) -> int:
	return amount.values().reduce(func(sum: int, more: int) -> int: return sum + more, 0)


## Such as "$20, 4 wood". Returns `nothing` when there is none.
static func words(amount: Dictionary, nothing := "nothing") -> String:
	var said: Array[String] = []
	for kind in KINDS:
		if amount.get(kind, 0) > 0:
			said.append("$%d" % amount[kind] if kind == "cash" else "%d %s" % [amount[kind], WORDS[kind]])
	return ", ".join(said) if said else nothing


## False when this can't be an amount, for example because a save file was damaged.
static func is_amount(value: Variant) -> bool:
	return value is Dictionary and value.keys().all(func(kind: Variant) -> bool:
		return kind in KINDS and value[kind] is int and value[kind] >= 0)
