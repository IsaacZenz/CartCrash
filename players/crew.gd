class_name Crew
extends RefCounted
## Who is in one run, and which model plays which seat. Models are in players/people.

## Who players can choose from, with a line about each. To add someone, make their model
## with tools/make_art/make_people.py and add them here.
const PLAYABLE := {
	"hank": "Sold his truck to buy more wheels.",
	"june": "Has never once used the brake.",
	"otis": "Overdressed. Wants it to look like an accident.",
	"dolores": "Told her grandkids she's at bingo.",
	"gus": "Left a toga party in 2009. Still looking for his car.",
	"mabel": "Her last three carts are still in the lake.",
}
## The seat with the steering wheel.
const DRIVER := "driver"
## The seats people play. The host starts in the first, and Roster.take_seat() changes that.
## Each is also the name of a part in parts/data.
const SEATS: Array[String] = ["driver", "passenger", "passenger_2", "passenger_3"]

## Who plays each seat on each cart, by team and then in the order of SEATS, or "" for a seat that nobody
## has. A team without anyone is played by the computer, see `rivals`.
var casts: Dictionary
## The ones on your own cart.
var cast: Array[String]:
	get:
		return casts[Teams.mine]
	set(people):
		casts[Teams.mine] = people
## Who has what in their gear slot, as {team: {seat: gear}}.
var gear: Dictionary
## Who is on a cart that the computer plays, in the order of SEATS, such as "granny/3". See RivalKind.
var rivals: Array[String]
## See RunSetup.outfits.
var outfits: Dictionary


## Keeps copies, because people come and go and gear breaks, and the next run starts from the setup again.
func _init(setup: RunSetup) -> void:
	casts = setup.casts.duplicate()
	gear = setup.gear.duplicate(true)
	rivals = setup.rivals.duplicate()
	outfits = setup.outfits


## Everyone on a cart but the driver and the Little Guy.
static func is_passenger(type: String) -> bool:
	return SEATS.find(type) > 0


## The seats that someone in this cast has.
static func seats_of(people: Array[String]) -> Array[String]:
	return SEATS.filter(func(seat: String) -> bool:
		return SEATS.find(seat) < people.size() and people[SEATS.find(seat)] != "")


## The name of whoever plays this seat on your cart, for showing.
func name_in(seat: String) -> String:
	var number := SEATS.find(seat)
	return cast[number].capitalize() if number >= 0 and number < cast.size() else ""


## Nobody plays on this team, so the computer does.
func is_computer(team: String) -> bool:
	return casts[team].is_empty()


## Players on both carts: a versus match.
func is_battle() -> bool:
	return not (is_computer(Teams.BLUE) or is_computer(Teams.RED))


func person(team: String, def: PartDef, is_little: bool) -> PersonModel:
	if is_computer(team) and not is_little:
		return RivalKind.model_of(rival_in(def.resource_path.get_file().get_basename()), def.body_scale)
	var model := PersonModel.new(_model_name(team, def, is_little), def.body_scale)
	if is_little:
		model.add_to_head(Crown.new())
	else:
		GearLook.dress(model, gear_of(team, def.resource_path.get_file().get_basename()))
		var who := _model_name(team, def, is_little)
		model.add_child(Clothes.new(model, who, outfits.get(who)))
	return model


## What they have in their gear slot, or "".
func gear_of(team: String, seat: String) -> String:
	return gear.get(team, {}).get(seat, "")


## Who sits in this seat on the rival's cart.
func rival_in(seat: String) -> String:
	var number := SEATS.find(seat)
	return rivals[number] if number < rivals.size() else "townsfolk/%d" % number


func _model_name(team: String, def: PartDef, is_little: bool) -> String:
	if is_little:
		return "little_" + team
	var number := SEATS.find(def.resource_path.get_file().get_basename())
	var people: Array[String] = casts[team]
	return people[number] if number < people.size() and people[number] else PLAYABLE.keys()[number]
