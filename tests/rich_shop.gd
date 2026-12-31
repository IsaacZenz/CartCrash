class_name RichShop
## Makes everything affordable, for tests that aren't about money.

const PLENTY := 9999


static func fill(shop: Shop) -> void:
	for kind in Materials.KINDS:
		shop.pile[kind] = PLENTY
	for type in PartLibrary.for_building():
		if PartLibrary.find(type).family == PartDef.Family.JUNK:
			shop.spares[type] = PLENTY
