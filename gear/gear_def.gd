class_name GearDef
extends Resource
## One thing for your gear slot. Each file in gear/data is one of these, and can be edited in Godot.

## Shown in the gear shop. Left empty, the file name is used.
@export var title := ""
## One or two short lines for the gear shop.
@export var about := ""
## Cash. Gear costs nothing else.
@export var price := 50
## The script in gear/looks that builds the model and puts it on someone.
@export var look: Script
## The script in gear/uses that makes it work on foot. Empty when it is only a weapon.
@export var use: Script
## The name of a weapon that takes the place of your fists, or "".
@export var weapon := ""
## How many small things it holds instead of your hands. 0 leaves your hands free.
@export var holds := 0


func name_shown() -> String:
	return title if title else resource_path.get_file().get_basename().replace("_", " ")
