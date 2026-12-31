class_name ScrapValue
## What you get back for things that broke, or that you sell. It is always less than what they cost.

## The share of a part's price that its scrap is worth.
const PART := 0.5
## One small piece of loose scrap.
const PIECE := 2
## One wad of cash.
const CASH := 10
## Nothing else gives bones, apart from broken parts that were made of them.
const LIMB := {"bone": 4}
const FREE_WOOD := {"wood": 1}
const FREE_METAL := {"metal": 1}


static func of_piece(material: String) -> Dictionary:
	return {material: CASH if material == "cash" else PIECE}


## A broken piece of a base comes back for free, so its scrap can't be worth much either.
static func of_part(def: PartDef) -> Dictionary:
	if def.cost.is_empty() or def.is_base():
		return FREE_WOOD if def.finish in ["wood", "bark"] else FREE_METAL
	return Materials.share(def.cost, PART)


static func of_chunk(chunk: Debris) -> Dictionary:
	var worth := {}
	for piece in chunk.pieces:
		Materials.add(worth, of_part(piece.part.def))
	return worth
