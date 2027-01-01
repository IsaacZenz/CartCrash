class_name Vanity
## Every vanity item there is. They only change how you look, and never protect anyone.
##
## To add one, write a function in one of the files in hats/looks and add a line here with the
## same name. The booth, the mirror and the online game pick it up from there.

enum Slot { HAT, FACE, NECK, BACK }
## A trophy is never in the booth. You only get it for beating the game.
enum Rarity { COMMON, RARE, LEGENDARY, TROPHY }

const C := Rarity.COMMON
const R := Rarity.RARE
const L := Rarity.LEGENDARY
const T := Rarity.TROPHY
const LOOKS := "res://hats/looks/%s.gd"

const SLOT_NAMES := {Slot.HAT: "Hats", Slot.FACE: "Face", Slot.NECK: "Neck", Slot.BACK: "Back"}
const RARITY_NAMES := {C: "common", R: "rare", L: "legendary", T: "trophy"}
const RARITY_COLORS := {C: Color("efe6d2"), R: Color("7cc4ff"), L: Color("ffcf4a"), T: Color("ff9d5c")}

## The file in hats/looks: {slot, items: {name of the function: [what it is called, how rare]}}
const FILES := {
	"classic_hats": {slot = Slot.HAT, items = {
		"top_hat": ["Top hat", C], "bowler": ["Bowler", C], "cowboy_hat": ["Cowboy hat", C],
		"bobble_hat": ["Bobble hat", C], "chef_hat": ["Chef's hat", C], "propeller_cap": ["Propeller cap", R],
		"graduation_cap": ["Graduation cap", C], "sombrero": ["Sombrero", R], "bonnet": ["Bonnet", C],
		"fishing_hat": ["Fishing hat", C]}},
	"food_hats": {slot = Slot.HAT, items = {
		"pancakes": ["Stack of pancakes", R], "fried_egg": ["Fried egg", C], "burger": ["Burger", R],
		"birthday_cake": ["Birthday cake", R], "fresh_fish": ["Fresh fish", C], "banana_peel": ["Banana peel", C],
		"pineapple": ["Pineapple", C]}},
	"odd_hats": {slot = Slot.HAT, items = {
		"traffic_cone": ["Traffic cone", C], "party_hat": ["Party hat", C], "plunger": ["Stuck plunger", R],
		"rubber_duck": ["Rubber duck", R], "lampshade": ["Lampshade", C], "flower_pot": ["Flower pot", C],
		"foil_hat": ["Tinfoil hat", C], "satellite_dish": ["Satellite dish", R], "viking_helmet": ["Viking helmet", R],
		"bucket_of_paint": ["Bucket of paint", R]}},
	"grand_hats": {slot = Slot.HAT, items = {
		"bigger_crown": ["Bigger crown", L], "wizard_hat": ["Wizard hat", R], "jester_hat": ["Jester hat", R],
		"halo": ["Undeserved halo", L], "disco_ball": ["Disco ball", L], "roosting_chicken": ["Roosting chicken", L],
		"traffic_light": ["Traffic light", L], "tiny_cart": ["Tiny cart", L],
		"champion_crown": ["Champion's crown", T]}},
	"face_things": {slot = Slot.FACE, items = {
		"round_glasses": ["Round glasses", C], "star_shades": ["Star shades", R], "heart_shades": ["Heart shades", C],
		"deal_with_it": ["Cool shades", R], "movie_glasses": ["3D glasses", C], "monocle": ["Monocle", C],
		"clown_nose": ["Clown nose", C], "carrot_nose": ["Carrot nose", C],
		"handlebar_mustache": ["Handlebar mustache", C], "disguise": ["Perfect disguise", R],
		"long_beard": ["Long beard", R], "swim_goggles": ["Snorkel", C], "googly_eyes": ["Googly eyes", L],
		"clout_goggles": ["Clout goggles", T]}},
	"neck_things": {slot = Slot.NECK, items = {
		"bow_tie": ["Bow tie", C], "striped_scarf": ["Striped scarf", C], "gold_chain": ["Gold chain", R],
		"flower_lei": ["Flower necklace", C], "cowbell": ["Cowbell", R], "medal": ["Medal for something", C],
		"ruff_collar": ["Fancy ruff", R], "novelty_tie": ["Fish tie", C], "toilet_seat": ["Toilet seat", L],
		"gold_medal": ["Gold medal", T]}},
	"back_things": {slot = Slot.BACK, items = {
		"hero_cape": ["Hero cape", C], "golden_cape": ["Golden cape", L], "angel_wings": ["Angel wings", R],
		"butterfly_wings": ["Butterfly wings", R], "wind_up_key": ["Wind-up key", L], "shark_fin": ["Shark fin", C],
		"bottle_rockets": ["Cola jetpack", R], "red_balloon": ["Red balloon", C], "teddy_backpack": ["Teddy backpack", C]}},
}

## {item: name of its file}, filled in the first time it is needed.
static var _file_of := {}


static func all() -> Array:
	return _files().keys()


## What the fortune teller gives away.
static func prizes() -> Array:
	return all().filter(func(item: String) -> bool: return rarity(item) != T)


static func trophies() -> Array:
	return all().filter(func(item: String) -> bool: return rarity(item) == T)


static func has(item: Variant) -> bool:
	return item is String and _files().has(item)


static func slot(item: String) -> Slot:
	return FILES[_files()[item]].slot


static func title(item: String) -> String:
	return FILES[_files()[item]].items[item][0]


static func rarity(item: String) -> Rarity:
	return FILES[_files()[item]].items[item][1]


static func in_slot(which: Slot) -> Array:
	return all().filter(func(item: String) -> bool: return slot(item) == which)


## A new model of it. See VanityLook for which way it faces.
static func build(item: String) -> Node3D:
	return load(LOOKS % _files()[item]).call(item)


## What someone wears is {slot: item}. This leaves out whatever isn't right, because it may come
## from a damaged file or from another computer.
static func clean(outfit: Variant) -> Dictionary:
	var fine := {}
	if outfit is Dictionary:
		for item: Variant in outfit.values():
			if has(item):
				fine[slot(item)] = item
	return fine


static func _files() -> Dictionary:
	if _file_of.is_empty():
		for file: String in FILES:
			for item: String in FILES[file].items:
				_file_of[item] = file
	return _file_of
