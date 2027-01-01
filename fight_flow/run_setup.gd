class_name RunSetup
extends RefCounted
## Everything needed to build a run. Two computers with the same setup build the same run.

## Who plays each seat on your cart. See Crew.cast.
var cast: Array[String] = []
## What everyone has in their gear slot. See Crew.gear.
var gear := {}
## Who is on the rival's cart, in the order of Crew.SEATS, such as "granny/3". See RivalKind.
var rivals: Array[String] = []
## What is special about their cart, see RivalTricks.
var trick := ""
## Rivals beaten before this one. It decides which hill this is, see Level.
var beaten := 0
## Your team just beat the game, so first there is a party on this hill. See Ceremony.
var is_party := false
var player_plan: Array[PlannedPart] = []
var rival_plan: Array[PlannedPart] = []
## How far to the side the rival starts, in metres.
var rival_x := 0.0
var cargo_size := 0
## Cash for getting their Little Guy while yours stays on.
var prize := 0
## Cash that falls out when your Little Guy is knocked off.
var at_stake := 0
## The share of the rival's loose scrap that is electrical.
var electrical := 0.0
## Decides which containers the rival carries.
var cargo_seed := 0
