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
## The seats people play, in the order they join: the host first.
const SEATS: Array[String] = ["driver", "passenger"]

## Who plays each seat on your cart, in the order of SEATS. A new run sets it.
static var cast: Array[String] = []


static func person(team: String, def: PartDef, is_little: bool) -> PersonModel:
	var model := PersonModel.new(_model_name(team, def, is_little), def.body_scale)
	if is_little:
		model.add_to_head(Crown.new())
	elif team == "blue":
		model.add_child(Clothes.new(model, _model_name(team, def, is_little)))
	return model


static func _model_name(team: String, def: PartDef, is_little: bool) -> String:
	if is_little:
		return "little_" + team
	var seat := def.resource_path.get_file().get_basename()
	if team != "blue":
		return "%s_%s" % [seat, team]
	var number := SEATS.find(seat)
	return cast[number] if number < cast.size() else PLAYABLE.keys()[number]
