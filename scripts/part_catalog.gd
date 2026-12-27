class_name PartCatalog
## Every kind of part, and the cart layouts made from them.
##
## Part fields: size (m), mass (kg), strength (how hard a hit its join survives,
## in kg*m/s), color, and an optional look or kind.
## A layout row is [part name, position, index of the part it is attached to, rotation in degrees].
## Row 0 is always the middle of the deck, which everything else hangs off.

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
	"little_guy": {size = Vector3(0.45, 0.95, 0.4), mass = 18.0, strength = 235.0, color = Color("ffd23f"), kind = "rider", scale = 0.85},
	"driver": {size = Vector3(0.5, 1.1, 0.45), mass = 32.0, strength = 390.0, color = Color("3f7fe0"), kind = "rider", scale = 1.0},
	"barrel": {size = Vector3(0.55, 0.75, 0.55), mass = 14.0, strength = 260.0, color = Color("4f9d69"), look = "barrel"},
	"crate": {size = Vector3(0.55, 0.55, 0.55), mass = 11.0, strength = 240.0, color = Color("d8a24a")},
	"fridge": {size = Vector3(0.6, 1.2, 0.55), mass = 36.0, strength = 420.0, color = Color("dfe9ea")},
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


static func layout(layout_name: String) -> Array:
	return BASE + EXTRAS[layout_name]


static func rival_layout(rng: RandomNumberGenerator) -> Dictionary:
	var layout_name: String = LAYOUT_NAMES[rng.randi() % LAYOUT_NAMES.size()]
	var rows := layout(layout_name)
	for junk in JUNK:
		var blocked: bool = layout_name == "Lancer" and junk[1].z < -1.0
		if not blocked and rng.randf() < 0.4:
			rows.append(junk)
	return {name = layout_name, rows = rows}
