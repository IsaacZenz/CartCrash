class_name RichShop
## Unlocks everything and makes it affordable, for tests that aren't about money.

const PLENTY := 9999


static func fill(shop: Shop) -> void:
	for kind in Materials.KINDS:
		shop.pile[kind] = PLENTY
	for type in PartLibrary.for_building():
		shop.unlocked[type] = true
		if PartLibrary.find(type).family == PartDef.Family.JUNK:
			shop.spares[type] = PLENTY
