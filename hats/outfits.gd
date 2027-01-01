class_name Outfits
## What each person on your side wears now, the same on every computer. OutfitLine fills it in.

## Who this computer plays.
static var me := ""
static var _worn := {}


static func of(person: String) -> Dictionary:
	return _worn.get(person, {})


static func dress(person: String, outfit: Dictionary) -> void:
	if of(person) == outfit:
		return
	_worn[person] = outfit.duplicate()
	Engine.get_main_loop().call_group(Clothes.group_of(person), "wear", outfit)
