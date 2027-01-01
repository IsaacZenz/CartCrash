class_name Place
extends Resource
## One biome: how its hill is shaped, what it looks like, what is on the road and who lives there.
## Each place is a file in places/data.

@export var title := ""
## A line about it. Not on the screen now, because the sign before a run stays short.
@export var about := ""

@export_group("Hill")
## From the middle of the valley to the top of the slope, in metres.
@export var length := 94.0
@export var top := 31.0
## How far the road swings aside, in metres. 0 is straight.
@export var winding := 0.0
## Height of the humps in the road, in metres.
@export var humps := 0.0
## How steeply the ground rises beside the road.
@export var bank := 0.075
## How wild the land beyond is. 0 is flat.
@export var rolling := 1.0
## Solid walls this far from the middle of the road, or 0 for none.
@export var walls := 0.0

@export_group("Looks")
@export var ground: Shader
## Handed to the ground shader.
@export var ground_look := {}
## File names in places/scenery.
@export var scenery: Array[String] = []
## Settings for that scenery, such as which trees.
@export var scenery_look := {}
@export var sunlight := Color("fff1d6")
@export var sun_energy := 1.35
@export var haze := Color("b7c7d4")
@export var haze_density := 0.0022
## The photographed afternoon sky when empty, or else the colors at the top and the horizon.
@export var sky: Array[Color] = []
@export var has_stars := false

@export_group("Road")
## What stands or runs on each side of the road: {name from Obstacles.KINDS: how many}.
@export var obstacles := {}
## The same for spots of ground: {name from Patches.KINDS: how many}.
@export var patches := {}
## Cars and light posts beside the road. They are solid. See Roadside.
@export var has_parked_cars := false

@export_group("Rivals")
## Who you meet here for the first time. File names in rivals/kinds.
@export var new_kinds: Array[String] = []
## What their carts are built on.
@export var rival_base := "deck"
@export var boss := ""
## The boss's base, and what is bolted to the front of it.
@export var boss_base := "aluminum_base"
@export var boss_weapon := "log_ram"
