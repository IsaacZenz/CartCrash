class_name Crew
## Decides which model plays which seat. Models are in players/people.

## Who players can choose from, with a line about each. To add someone, make their model
## with tools/make_art/make_people.py and add them here.
const PLAYABLE := {
	"hank": "Sold his truck to buy more wheels.",
	"june": "Has never once used the brake.",
	"otis": "Overdressed. Wants it to look like an accident.",
	"dolores": "Told her grandkids she's at bingo.",
}
## The seats people play: the host's first. Each is also the name of a part in parts/data.
const SEATS: Array[String] = ["driver", "passenger", "passenger_2", "passenger_3"]
## Models for the other team, in the order of SEATS.
const RIVALS: Array[String] = ["driver_red", "passenger_red", "driver_red", "passenger_red"]

## Who plays each seat on your cart, in the order of SEATS, or "" for a seat that nobody has.
## A new run sets it.
static var cast: Array[String] = []
## Who has what in their gear slot, as {team: {seat: gear}}. A new run sets it.
static var gear := {}


## Everyone on a cart but the driver and the Little Guy.
static func is_passenger(type: String) -> bool:
	return SEATS.find(type) > 0


## The seats that someone in this cast has.
static func seats_of(people: Array[String]) -> Array[String]:
	return SEATS.filter(func(seat: String) -> bool:
		return SEATS.find(seat) < people.size() and people[SEATS.find(seat)] != "")


static func person(team: String, def: PartDef, is_little: bool) -> PersonModel:
	var model := PersonModel.new(_model_name(team, def, is_little), def.body_scale)
	if is_little:
		model.add_to_head(Crown.new())
	else:
		GearLook.dress(model, team, def.resource_path.get_file().get_basename())
		if team == "blue":
			model.add_child(Clothes.new(model, _model_name(team, def, is_little)))
	return model


static func _model_name(team: String, def: PartDef, is_little: bool) -> String:
	if is_little:
		return "little_" + team
	var number := SEATS.find(def.resource_path.get_file().get_basename())
	if team != "blue":
		return RIVALS[number]
	return cast[number] if number < cast.size() and cast[number] else PLAYABLE.keys()[number]
