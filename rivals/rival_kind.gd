class_name RivalKind
extends Resource
## One kind of rival, such as a granny. Everyone of a kind has the same habits, so players can learn
## them. One file per kind in rivals/kinds, and the file name is its name.
##
## Someone in a crew is written as "granny/3": the kind, and a number that picks between its
## people and weapons.

const FOLDER := "res://rivals/kinds/%s.tres"

static var _loaded := {}

## What to call one, and more of them. Not on the screen now either.
@export var title := ""
@export var plural := ""
## What players should know about them. Not on the screen now, because the sign before a run stays short.
@export var about := ""
## Models in players/people.
@export var people: Array[String] = []
## Each has dress(model, number), which adds hats and other things to a model.
@export var look: Script
## What they carry, by name from fighting/weapons. "" is bare hands. The list may be longer than
## that of the people.
@export var weapons: Array[String] = [""]
## Speed compared to other rivals. The list goes along with `people`.
@export var pace: Array[float] = [1.0]
## Divides what a hit takes, until the first knockout sends their hat flying.
@export var toughness := 1.0

@export_group("Habits")
## How close you may come before they swing at you, in metres.
@export var temper := 1.7
## Seconds they come after someone who hit them.
@export var grudge := 5.0
## The material they go for first, such as "cash". It goes straight to their bin.
@export var likes := ""

@export_group("Shooting")
## What they throw or fire, from fighting/shots, or "".
@export var shot := ""
## The nearest and farthest they do it from, in metres.
@export var shot_range := Vector2(3, 10)
## Seconds between shots.
@export var shot_rest := 4.0
## How many they fire in a row each time.
@export var shot_burst := 1
## How far off they may aim, in radians.
@export var shot_miss := 0.05


static func find(kind: String) -> RivalKind:
	if not _loaded.has(kind):
		_loaded[kind] = load(FOLDER % kind)
	return _loaded[kind]


static func of(member: String) -> RivalKind:
	return find(member.get_slice("/", 0))


static func number_of(member: String) -> int:
	return int(member.get_slice("/", 1))


## The dressed model of someone in a crew.
static func model_of(member: String, body_scale: float) -> PersonModel:
	var kind := of(member)
	var number := number_of(member)
	var model := PersonModel.new(kind.people[number % kind.people.size()], body_scale)
	if kind.look:
		kind.look.dress(model, number)
	model.hold(kind.weapon_of(number))
	return model


func weapon_of(number: int) -> String:
	return weapons[number % weapons.size()]


func pace_of(number: int) -> float:
	return pace[number % pace.size()]
