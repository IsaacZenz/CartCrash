class_name TestGame
## A game for trying things out, with everything unlocked and nothing that runs out. It has its own
## save and its own wardrobe, so your real ones never notice.
##
## It is only for while the game is being made. To take it out, delete this file and whatever names
## TestGame or SaveSlot.TEST.

const PLENTY := 9999


static func is_it(slot: SaveSlot) -> bool:
	return slot != null and slot.kind == SaveSlot.TEST


## Called after everything you buy, so the pile is always full.
static func fill(shop: Shop) -> void:
	for kind in Materials.KINDS:
		shop.pile[kind] = PLENTY
	for type in PartLibrary.for_building():
		shop.unlocked[type] = true
	Wardrobe.mine.tokens = PLENTY
