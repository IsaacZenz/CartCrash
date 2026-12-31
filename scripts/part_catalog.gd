class_name PartCatalog
## Every kind of part, the cart layouts made from them, and how a battered cart is patched up.
##
## Part fields: size (m), mass (kg), strength (how hard a push its join holds without
## wearing, in kg*m/s), color, and an optional look or kind.
## A layout row is [part name, position, index of the part it is attached to].
## Row 0 is always the middle of the deck, which everything else hangs off.
##
## A build is a list of dictionaries: {type, at, parent, tilt, health},
## plus an optional hold that scales its strength. Its first
## rows always match BASE one to one, so a missing wheel is easy to spot and replace.

const PARTS := {
	"deck": {size = Vector3(1.6, 0.22, 1.1), mass = 34.0, strength = 1500.0, color = Color("a8713f")},
	"wheel": {size = Vector3(0.2, 0.7, 0.7), mass = 7.0, strength = 520.0, color = Color("3b3b44"), kind = "wheel"},
	"plank_wall": {size = Vector3(1.5, 0.75, 0.12), mass = 9.0, strength = 420.0, color = Color("c98f52")},
	"side_plank": {size = Vector3(0.1, 0.5, 1.5), mass = 6.0, strength = 300.0, color = Color("d9a566")},
	"metal_wall": {size = Vector3(1.6, 0.9, 0.12), mass = 26.0, strength = 950.0, color = Color("8b9aa8")},
	"metal_side": {size = Vector3(0.1, 0.7, 1.7), mass = 18.0, strength = 650.0, color = Color("7a8996")},
	"log_ram": {size = Vector3(0.36, 0.36, 1.7), mass = 24.0, strength = 1000.0, color = Color("7d5230"), look = "rod"},
	"lance": {size = Vector3(0.16, 0.16, 3.4), mass = 9.0, strength = 700.0, color = Color("e8d9b0"), look = "rod"},
	"lance_post": {size = Vector3(0.22, 0.85, 0.22), mass = 7.0, strength = 800.0, color = Color("a8713f")},
	"mattress": {size = Vector3(1.4, 0.9, 0.3), mass = 8.0, strength = 700.0, color = Color("e9eef5")},
	"chair": {size = Vector3(0.6, 0.35, 0.6), mass = 6.0, strength = 620.0, color = Color("d5483e"), look = "chair"},
	"stool": {size = Vector3(0.5, 0.25, 0.5), mass = 4.0, strength = 560.0, color = Color("55606e")},
	"little_guy": {size = Vector3(0.45, 0.95, 0.4), mass = 18.0, strength = 215.0, color = Color("ffd23f"), kind = "rider", scale = 0.85},
	"driver": {size = Vector3(0.5, 1.1, 0.45), mass = 32.0, strength = 260.0, color = Color("3f7fe0"), kind = "rider", scale = 1.0},
	"barrel": {size = Vector3(0.55, 0.75, 0.55), mass = 14.0, strength = 260.0, color = Color("4f9d69"), look = "barrel"},
	"crate": {size = Vector3(0.55, 0.55, 0.55), mass = 11.0, strength = 240.0, color = Color("d8a24a")},
	"fridge": {size = Vector3(0.6, 1.2, 0.55), mass = 36.0, strength = 420.0, color = Color("dfe9ea")},
	"wood_wheel": {size = Vector3(0.16, 0.66, 0.66), mass = 6.0, strength = 420.0, color = Color("b98548"), kind = "wheel", grip = 0.75, wobble = 0.13},
	"scrap_deck": {size = Vector3(1.5, 0.16, 1.1), mass = 22.0, strength = 1000.0, color = Color("c7a06b"), look = "slats"},
	"bucket": {size = Vector3(0.5, 0.35, 0.5), mass = 4.0, strength = 520.0, color = Color("7f9fb5"), look = "bucket"},
	"toilet": {size = Vector3(0.5, 0.7, 0.65), mass = 24.0, strength = 420.0, color = Color("f3f5f7"), look = "toilet"},
	"door": {size = Vector3(0.95, 1.5, 0.09), mass = 15.0, strength = 420.0, color = Color("4f8f8a"), look = "door"},
	"stop_sign": {size = Vector3(0.8, 0.8, 0.08), mass = 7.0, strength = 380.0, color = Color("d5483e"), look = "disc"},
	"pole": {size = Vector3(0.14, 0.14, 2.6), mass = 9.0, strength = 560.0, color = Color("9aa3ab"), look = "rod"},
	"lid": {size = Vector3(0.75, 0.75, 0.08), mass = 5.0, strength = 300.0, color = Color("a9b4bd"), look = "disc"},
}

const LAYOUT_NAMES: Array[String] = ["Soapbox", "Brick", "Lancer"]

## Shared by every layout: three deck pieces, four wheels, two seats, two riders.
const BASE := [
	["deck", Vector3(0, 0, 0), -1],
	["deck", Vector3(0, 0, -1.1), 0],
	["deck", Vector3(0, 0, 1.1), 0],
	["wheel", Vector3(-0.95, -0.12, -1.2), 1],
	["wheel", Vector3(0.95, -0.12, -1.2), 1],
	["wheel", Vector3(-0.95, -0.12, 1.2), 2],
	["wheel", Vector3(0.95, -0.12, 1.2), 2],
	["chair", Vector3(0, 0.29, -0.15), 0],
	["little_guy", Vector3(0, 0.95, -0.12), 7],
	["stool", Vector3(0, 0.24, 1.1), 2],
	["driver", Vector3(0, 0.92, 1.1), 9],
]

const EXTRAS := {
	"Soapbox": [
		["plank_wall", Vector3(0, 0.49, -1.55), 1],
		["log_ram", Vector3(0, 0.1, -2.4), 1],
		["side_plank", Vector3(-0.8, 0.36, -0.1), 0],
		["side_plank", Vector3(0.8, 0.36, -0.1), 0],
	],
	"Brick": [
		["metal_wall", Vector3(0, 0.56, -1.55), 1],
		["metal_wall", Vector3(0, 0.56, -1.75), 1],
		["metal_side", Vector3(-0.82, 0.46, -0.1), 0],
		["metal_side", Vector3(0.82, 0.46, -0.1), 0],
	],
	"Lancer": [
		["lance_post", Vector3(0.35, 0.53, -1.3), 1],
		["lance", Vector3(0.35, 1.0, -2.7), 11],
		["mattress", Vector3(-0.1, 0.56, -0.95), 1],
	],
}

## Junk a rival may have bolted on, so no two look quite the same.
const JUNK := [
	["barrel", Vector3(-0.5, 0.48, 0.6), 0],
	["crate", Vector3(0.5, 0.39, 0.6), 0],
	["fridge", Vector3(0, 0.71, 1.75), 2],
	["lid", Vector3(0, 0.95, -1.85), 1],
	["barrel", Vector3(0.52, 0.48, -1.15), 1],
	["crate", Vector3(-0.52, 0.39, -1.15), 1],
]


## Patching up also restores this much wear on the parts that survived (1 is good as new).
const REPAIR := 0.3

## How firmly a rival's Little Guy holds on, against 1 for yours. The rival resets every
## run, so without this a duel drags on for about eight crashes.
const RIVAL_HOLD := 0.55

## Free replacements for the parts a cart can't roll without.
const BASIC := {"deck": "scrap_deck", "scrap_deck": "scrap_deck", "wheel": "wood_wheel", "chair": "bucket", "stool": "bucket"}

## Places a random piece of scrap can be bolted on while patching up: what fits, where, and to what.
const PATCH_SPOTS := [
	[["door", "plank_wall", "stop_sign", "lid"], Vector3(0.1, 0.75, -1.72), 1],
	[["pole", "log_ram"], Vector3(-0.45, 0.35, -2.2), 1],
	[["pole", "lance"], Vector3(0.4, 1.0, -2.0), 1],
	[["door", "side_plank", "stop_sign"], Vector3(-0.95, 0.6, -0.1), 0],
	[["door", "side_plank", "stop_sign"], Vector3(0.95, 0.6, -0.1), 0],
	[["toilet", "barrel", "crate"], Vector3(0.5, 0.45, 0.62), 0],
	[["toilet", "barrel", "crate"], Vector3(-0.5, 0.45, 0.62), 0],
	[["fridge", "toilet", "crate"], Vector3(0, 0.6, 1.8), 2],
]


static func fresh_build(layout_name: String) -> Array[Dictionary]:
	return _from_rows(BASE + EXTRAS[layout_name])


static func rival_build(rng: RandomNumberGenerator) -> Dictionary:
	var layout_name: String = LAYOUT_NAMES[rng.randi() % LAYOUT_NAMES.size()]
	var rows: Array = BASE + EXTRAS[layout_name]
	for junk in JUNK:
		var blocked: bool = layout_name == "Lancer" and junk[1].z < -1.0
		if not blocked and rng.randf() < 0.4:
			rows.append(junk)
	var build := _from_rows(rows)
	for row in build:
		if row.type == "little_guy":
			row.hold = RIVAL_HOLD
	return {name = layout_name, build = build}


## Turns what is left of a cart into its next build. Broken parts stay gone, except that
## anything it needs to roll comes back as a basic part. Returns the build and what changed.
static func patch_up(cart: Cart, add_scrap: bool, rng: RandomNumberGenerator) -> Dictionary:
	var build: Array[Dictionary] = []
	var notes: Array[String] = []
	var new_index := {}
	for i in cart.parts.size():
		var p := cart.parts[i]
		var is_base := i < BASE.size()
		if not p.attached and not is_base:
			continue
		var row := {type = p.type, at = p.at, parent = p.parent, tilt = p.visual_tilt, health = minf(p.health + REPAIR, 1.0), hold = p.hold}
		if p.kind == "rider":
			# Riders climb back on, but a loosened seat stays as loose as it was.
			row.health = p.health if p.attached else 1.0
			row.tilt = Vector3.ZERO
		elif not p.attached:
			row.type = BASIC.get(p.type, p.type)
			row.tilt = _crooked(rng, 0.06)
			row.health = 1.0
			notes.append(row.type.replace("_", " "))
		if not is_base:
			row.parent = new_index[p.parent]
		new_index[i] = build.size()
		build.append(row)
	if add_scrap:
		var piece := _bolt_on(build, rng)
		if piece:
			notes.append(piece.replace("_", " "))
	return {build = build, notes = notes}


static func _bolt_on(build: Array[Dictionary], rng: RandomNumberGenerator) -> String:
	var free := PATCH_SPOTS.filter(func(spot: Array) -> bool:
		return build.slice(BASE.size()).all(func(row: Dictionary) -> bool:
			return row.at.distance_to(spot[1]) > 0.55))
	if free.is_empty():
		return ""
	var spot: Array = free[rng.randi() % free.size()]
	var type: String = spot[0][rng.randi() % spot[0].size()]
	build.append({type = type, at = spot[1], parent = spot[2], tilt = _crooked(rng, 0.3), health = 1.0})
	return type


static func _crooked(rng: RandomNumberGenerator, most: float) -> Vector3:
	return Vector3(rng.randf_range(-most, most), rng.randf_range(-most, most), rng.randf_range(-most, most))


static func _from_rows(rows: Array) -> Array[Dictionary]:
	var build: Array[Dictionary] = []
	for row: Array in rows:
		build.append({type = row[0], at = row[1], parent = row[2], tilt = Vector3.ZERO, health = 1.0})
	return build
