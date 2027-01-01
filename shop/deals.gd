class_name Deals
## Counts what both shops bought and sold, in Shop.deals. Friends get the shop after every change, so
## everyone's shopkeepers can tell that something was sold. See Keeper.

## The shop and what it did, for each kind of edit. See Blueprint.
const KINDS := {
	"take": "scrap buy", "unlock": "scrap buy", "sell": "scrap sell", "sell_all": "scrap sell",
	"buy_gear": "gear buy", "sell_gear": "gear sell",
}

## How often someone sold the whole cart, and who did it last.
const CLEARED := "cleared"
const CLEARED_BY := "cleared by"


static func note(shop: Shop, edit: Array) -> void:
	if shop and KINDS.has(edit[0]):
		var kind: String = KINDS[edit[0]]
		shop.deals[kind] = count(shop, kind) + 1
		if edit[0] == "sell_all":
			shop.deals[CLEARED] = count(shop, CLEARED) + 1
			shop.deals[CLEARED_BY] = edit[1]


static func count(shop: Shop, kind: String) -> int:
	var found: Variant = shop.deals.get(kind)
	return found if found is int else 0
