class_name ObstacleDef
extends Resource
## One kind of obstacle. Each is a file in obstacles/data.

enum Moves {
	STANDS,  ## Stays where it is until something hits it.
	CROSSES,  ## Runs across the road when a cart comes.
	ROLLS,  ## Rolls down from the side when a cart comes.
	SWINGS,  ## Hangs from ropes over the road.
	TRAPS,  ## Hurts whoever is in the wrong half of the road at the wrong moment.
	STAYS,  ## Stands beside the road and stops a cart. See Smasher.
}

@export var title := ""
@export var moves := Moves.STANDS
@export var size := Vector3.ONE
@export var mass := 20.0
## A ball rolls, everything else has a box around it.
@export var is_round := false
## File name in obstacles/looks.
@export var look := ""

@export_group("When a cart comes")
## In metres per second.
@export var speed := 0.0
## How far away a cart is when it starts to move, in metres.
@export var notices := 0.0
## Turns over and over as it goes.
@export var tumbles := false
## Someone who goes along, and jumps clear in time.
@export var companion := ""

@export_group("When it is hit")
## Seconds before it gets back on its legs, or 0 to stay down.
@export var gets_up := 0.0
## Dollars your team pays for hitting it.
@export var bill := 0
## A name from Sounds.
@export var sound := "bonk"

@export_group("Beside the road")
## File name in obstacles/looks. It is made with a paint and whether it is smashed.
@export var model := ""
## The share of its speed a cart keeps.
@export var leaves := 0.2
## Falls over, instead of being shoved aside.
@export var topples := false

@export_group("Trap")
## Seconds from one time to the next, and the share of that it is dangerous.
@export var period := 2.4
@export var share := 0.5
## What it reaches, in metres above the road.
@export var lowest := 0.0
@export var highest := 1.0
## Load on each part it hits, to compare with the strength of parts.
@export var bite := 0.0
