class_name RichShop
## Unlocks everything and makes it affordable, for tests that aren't about money.

const PLENTY := 9999


static func fill(shop: Shop) -> void:
	for kind in Materials.KINDS:
		shop.pile[kind] = PLENTY
	for type in PartLibrary.for_building():
		shop.unlocked[type] = true
	# Your hands are empty after a special buy, so it shouldn't be up to chance whether a test meets one.
	shop.specials = ["tusks", "rib_cage"]
