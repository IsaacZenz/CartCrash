class_name StarterCarts
## The carts you can pick at the start.
## Each row is [part name, position, index of the part it is attached to], and may end with
## how it is turned.

const NAMES: Array[String] = ["Box", "Soapbox", "Brick", "Lancer"]
## The Box is where players start. It is too plain for a rival.
const RIVAL_NAMES: Array[String] = ["Soapbox", "Brick", "Lancer"]

## Row of BASE that other files need.
const BACK_DECK := 2

## Shared by every cart: three deck pieces, four wheels, two metal pails to sit
## on, two riders and a steering wheel.
## Row 0 is the middle of the deck, which everything else hangs off.
const BASE := [
	["deck", Vector3(0, 0, 0), -1],
	["deck", Vector3(0, 0, -1.1), 0],
	["deck", Vector3(0, 0, 1.1), 0],
	["wheel", Vector3(-0.95, -0.12, -1.2), 1],
	["wheel", Vector3(0.95, -0.12, -1.2), 1],
	["wheel", Vector3(-0.95, -0.12, 1.2), 2],
	["wheel", Vector3(0.95, -0.12, 1.2), 2],
	["bucket", Vector3(0, 0.29, -0.15), 0],
	["little_guy", Vector3(0, 0.86, -0.1), 7],
	["bucket", Vector3(0, 0.29, 1.1), 2],
	["driver", Vector3(0, 0.98, 1.1), 9],
	["pot_lid_wheel", Vector3(0, 0.535, 0.65), 9],
]

const EXTRAS := {
	"Box": [
		["low_board", Vector3(-0.77, 0.26, -0.8), 1],
		["low_board", Vector3(0.77, 0.26, -0.8), 1],
		["low_board", Vector3(-0.77, 0.26, 0.8), 2],
		["low_board", Vector3(0.77, 0.26, 0.8), 2],
		["low_board", Vector3(0, 0.26, -1.62), 1, Vector3(0, PI / 2.0, 0)],
		["low_board", Vector3(0, 0.26, 1.62), 2, Vector3(0, PI / 2.0, 0)],
	],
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
		["lance", Vector3(0.35, 1.0, -2.7), 12],
		["mattress", Vector3(-0.1, 0.56, -0.95), 1],
	],
}


static func rows(cart_name: String) -> Array:
	return BASE + EXTRAS[cart_name]


static func plan(cart_name: String) -> Array[PlannedPart]:
	var parts := PlannedPart.from_rows(rows(cart_name))
	if cart_name == "Box":
		for part in parts:
			part.type = part.def().basic_version if part.type == "wheel" else part.type
	return parts
