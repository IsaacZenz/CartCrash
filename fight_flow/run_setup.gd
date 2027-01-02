class_name RunSetup
extends RefCounted
## Everything needed to build a run. Two computers with the same setup build the same run.

## Who plays each seat on each cart, by team. See Crew.casts.
var casts := {Teams.BLUE: [] as Array[String], Teams.RED: [] as Array[String]}
## What everyone has in their gear slot. See Crew.gear.
var gear := {}
## Who is on the red cart when the computer plays it, in the order of Crew.SEATS, such as "granny/3". See RivalKind.
var rivals: Array[String] = []
## Only for a replay: what each person wore then, by name. Everyone else wears what they wear now. See Outfits.
var outfits := {}
## What is special about their cart, see LevelCarts.
var trick := ""
## Rivals beaten before this one. It decides which hill this is, see Level.
var beaten := 0
## Your team just beat the game, so first there is a party on this hill. See Ceremony.
var is_party := false
var blue_plan: Array[PlannedPart] = []
var red_plan: Array[PlannedPart] = []
## How far to the side the red cart starts, in metres.
var red_x := 0.0
var cargo_size := 0
## Cash for getting their Little Guy while yours stays on.
var prize := 0
## Cash that falls out when the blue Little Guy is knocked off.
var at_stake := 0
## The share of the rival's loose scrap that is electrical.
var electrical := 0.0
## For a versus duel: the score so far, the round and the name of the cart, see Bout. Empty for the game
## against the computer.
var versus := {}
## Decides which containers the rival carries.
var cargo_seed := 0
## Decides every roll of the dice during the run, see Luck.
var luck_seed := 0
