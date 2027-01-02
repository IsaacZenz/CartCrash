class_name Crew
## Decides which model plays which seat. Models are in players/people.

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
## has. A team without anyone is played by the computer, see `rivals`. A new run sets it.
static var casts := {
	Teams.BLUE: [PLAYABLE.keys()[0]] as Array[String],
	Teams.RED: [] as Array[String],
}
## The ones on your own cart.
static var cast: Array[String]:
	get:
		return casts[Teams.mine]
	set(people):
		casts[Teams.mine] = people
## Who has what in their gear slot, as {team: {seat: gear}}. A new run sets it.
static var gear := {}
## Who is on a cart that the computer plays, in the order of SEATS, such as "granny/3". See RivalKind. A new
## run sets it.
static var rivals: Array[String] = []


## Everyone on a cart but the driver and the Little Guy.
static func is_passenger(type: String) -> bool:
	return SEATS.find(type) > 0


## The seats that someone in this cast has.
static func seats_of(people: Array[String]) -> Array[String]:
	return SEATS.filter(func(seat: String) -> bool:
		return SEATS.find(seat) < people.size() and people[SEATS.find(seat)] != "")


## The name of whoever plays this seat on your cart, for showing.
static func name_in(seat: String) -> String:
	var number := SEATS.find(seat)
	return cast[number].capitalize() if number >= 0 and number < cast.size() else ""


## Nobody plays on this team, so the computer does.
static func is_computer(team: String) -> bool:
	return casts[team].is_empty()


## Players on both carts: a versus match.
static func is_battle() -> bool:
	return not (is_computer(Teams.BLUE) or is_computer(Teams.RED))


static func person(team: String, def: PartDef, is_little: bool) -> PersonModel:
	if is_computer(team) and not is_little:
		return RivalKind.model_of(rival_in(def.resource_path.get_file().get_basename()), def.body_scale)
	var model := PersonModel.new(_model_name(team, def, is_little), def.body_scale)
	if is_little:
		model.add_to_head(Crown.new())
	else:
		GearLook.dress(model, team, def.resource_path.get_file().get_basename())
		model.add_child(Clothes.new(model, _model_name(team, def, is_little)))
	return model


## Who sits in this seat on the rival's cart.
static func rival_in(seat: String) -> String:
	var number := SEATS.find(seat)
	return rivals[number] if number < rivals.size() else "townsfolk/%d" % number


static func _model_name(team: String, def: PartDef, is_little: bool) -> String:
	if is_little:
		return "little_" + team
	var number := SEATS.find(def.resource_path.get_file().get_basename())
	var people: Array[String] = casts[team]
	return people[number] if number < people.size() and people[number] else PLAYABLE.keys()[number]
