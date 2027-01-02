class_name Weapon
extends Resource
## Something to hit people with. One file per weapon in fighting/weapons, and the file name is its
## name. Rivals' weapons and yours follow the same rules.

const FOLDER := "res://fighting/weapons/%s.tres"

static var _loaded := {}

## What to call it, such as "pirate sword".
@export var title := ""
## How far it reaches, in metres.
@export var reach := 1.35
## How much of someone's wits a hit takes. 1 is a knockout.
@export var power := 0.6
## How hard it sends them away, in m/s.
@export var push := 4.0
## How often a limb comes off someone this knocks out, from 0 to 1.
@export var limb_chance := 0.0
## Takes legs too, and not only arms.
@export var cuts_legs := false
## Comes down from above instead of straight ahead.
@export var is_overhead := false
## Falls out of a rival's hand in a knockout, and then anyone on your team can take it.
@export var can_be_taken := false
## Wads of cash that burst out of it when a rival who has it is knocked out. It is gone after that.
@export var wads := 0
## Builds the model, with the grip in the middle and the business end up. Empty for bare hands.
@export var look: Script


static func find(weapon: String) -> Weapon:
	if not _loaded.has(weapon):
		_loaded[weapon] = load(FOLDER % weapon)
	return _loaded[weapon]


## Which kinds of limb it takes off this time. Usually none.
func roll_limbs(luck: Luck) -> Array[String]:
	if luck.randf() >= limb_chance:
		return []
	return Limbs.ALL if cuts_legs else (["arm_l", "arm_r"] as Array[String])
