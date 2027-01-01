class_name RivalTricks
## The trick that each rival's cart has, such as a snowplow or a cannon. You see it coming on the old
## computer in the workshop, so there is a reason to rebuild.
##
## Parts are rows like in StarterCarts, on top of its BASE, so the first one is number 12.

## Rivals beaten before you meet each trick. That rival always has it, and later ones may.
## The very first rival has none.
const FIRST := {
	"plow": 1, "spikes": 2, "tower": 3, "saws": 5, "rocket": 6, "cannon": 7, "scoop": 8, "harpoon": 10,
}
## How firmly the Little Guy sits on some of them, instead of RivalCarts.LITTLE_GUY_HOLD. A strong trick needs
## a weak spot, and a cannon or a scoop in front takes most of a crash.
const HOLD := {"tower": 0.3, "cannon": 0.3, "scoop": 0.32, "saws": 0.35}
## What the computer warns about when a boss comes. A boss has a weapon of its own, see Place.
const BOSS := "boss"
## The pail of the Little Guy in StarterCarts.BASE.
const LITTLE_SEAT := 7

const TO_LEFT := Vector3(0, PI / 2.0, 0)
const TO_RIGHT := Vector3(0, -PI / 2.0, 0)

const PARTS := {
	"plow": [
		["metal_wall", Vector3(0, 0.56, -1.55), 1],
		["metal_side", Vector3(-0.82, 0.46, -0.1), 0],
		["metal_side", Vector3(0.82, 0.46, -0.1), 0],
		["snow_plow", Vector3(0, 0.34, -1.96), 1],
	],
	"spikes": [
		["plank_wall", Vector3(0, 0.49, -1.55), 1],
		["side_plank", Vector3(-0.8, 0.36, -0.1), 0],
		["side_plank", Vector3(0.8, 0.36, -0.1), 0],
		["spike_row", Vector3(0, 0.3, -1.78), 12],
		["spike_row", Vector3(0, 0.7, -1.78), 12],
		["spike_row", Vector3(-1.02, 0.4, -0.1), 13, TO_LEFT],
		["spike_row", Vector3(1.02, 0.4, -0.1), 14, TO_RIGHT],
		["spike_row", Vector3(0, 0.0, 1.84), 2, Vector3(0, PI, 0)],
		["wheel_spikes", Vector3(-1.2, -0.12, -1.2), 3, TO_LEFT],
		["wheel_spikes", Vector3(1.2, -0.12, -1.2), 4, TO_RIGHT],
		["wheel_spikes", Vector3(-1.2, -0.12, 1.2), 5, TO_LEFT],
		["wheel_spikes", Vector3(1.2, -0.12, 1.2), 6, TO_RIGHT],
	],
	"tower": [
		["outhouse", Vector3(0, 1.06, -0.3), 0],
		["plank_wall", Vector3(0, 0.49, -1.55), 1],
	],
	"saws": [
		["plank_wall", Vector3(0, 0.49, -1.55), 1],
		["side_plank", Vector3(-0.8, 0.36, -0.1), 0],
		["side_plank", Vector3(0.8, 0.36, -0.1), 0],
		["saw_blade", Vector3(-0.5, 0.5, -2.085), 12],
		["saw_blade", Vector3(0.5, 0.5, -2.085), 12],
		["saw_blade", Vector3(-1.31, 0.4, -0.1), 13, TO_LEFT],
		["saw_blade", Vector3(1.31, 0.4, -0.1), 14, TO_RIGHT],
	],
	"rocket": [
		["plank_wall", Vector3(0, 0.49, -1.55), 1],
		["log_ram", Vector3(0, 0.1, -2.4), 1],
		["side_plank", Vector3(-0.8, 0.36, -0.1), 0],
		["side_plank", Vector3(0.8, 0.36, -0.1), 0],
		["jet_engine", Vector3(0, 0.45, 2.15), 2],
	],
	"cannon": [
		["pirate_cannon", Vector3(0, 0.41, -1.35), 1],
		["side_plank", Vector3(-0.8, 0.36, -0.1), 0],
		["side_plank", Vector3(0.8, 0.36, -0.1), 0],
	],
	"scoop": [
		["plank_wall", Vector3(0, 0.49, -1.55), 1],
		["side_plank", Vector3(-0.8, 0.36, -0.1), 0],
		["side_plank", Vector3(0.8, 0.36, -0.1), 0],
		["digger_scoop", Vector3(0, 0.225, -2.01), 1],
	],
	"harpoon": [
		["harpoon_gun", Vector3(0, 0.41, -1.2), 1],
		["log_ram", Vector3(0, 0.1, -2.4), 1],
		["side_plank", Vector3(-0.8, 0.36, -0.1), 0],
		["side_plank", Vector3(0.8, 0.36, -0.1), 0],
	],
}


## The trick of the rival you meet after beating this many, or "". Never the same one twice in a row.
static func pick(rng: RandomNumberGenerator, beaten: int, last := "") -> String:
	var met: Array = FIRST.keys().filter(func(trick: String) -> bool: return FIRST[trick] <= beaten and trick != last)
	for trick: String in FIRST:
		if FIRST[trick] == beaten:
			return trick
	return met[rng.randi() % met.size()] if met else ""


## The whole cart, without junk.
static func rows(trick: String) -> Array:
	return StarterCarts.BASE + PARTS[trick]


## Puts the Little Guy on the roof of the outhouse.
static func finish(plan: Array[PlannedPart], trick: String) -> void:
	if trick != "tower":
		return
	var house := plan[StarterCarts.BASE.size()]
	var seat := plan[LITTLE_SEAT]
	var top := house.at + Vector3.UP * (house.def().size.y + seat.def().size.y) / 2.0
	PlanTree.move(plan, LITTLE_SEAT, Transform3D(Basis.IDENTITY, top), StarterCarts.BASE.size())
