class_name Cheerer
extends Node3D
## Someone who celebrates, on the podium or in the crowd.

var _model: PersonModel
var _plan: Dictionary
var _pose := CheerPose.new()
var _facing := 0.0


func _init(model: PersonModel, body_scale: float, way: CheerPose.Way, start: float) -> void:
	_model = model
	_plan = BodyPlan.make(body_scale)
	_pose.way = way
	_pose.beat = start
	add_child(model)


## Someone on the podium, by their seat in Crew.SEATS or "little_guy".
static func winner(seat: String, team: String, cast: Array[String], number: int) -> Cheerer:
	var size := PartLibrary.find(seat).body_scale
	# Nobody up here only claps.
	var ways := CheerPose.Way.values().slice(0, CheerPose.Way.CLAP)
	if seat == "little_guy":
		var little := PersonModel.new("little_" + team, size)
		little.add_to_head(Crown.new())
		return Cheerer.new(little, size, CheerPose.Way.JUMP, 0.0)
	var person := cast[Crew.SEATS.find(seat)]
	var model := PersonModel.new(person, size)
	model.add_child(Clothes.new(model, person))
	return Cheerer.new(model, size, ways[(number + 1) % ways.size()], number * 1.7)


## Someone of the team that lost a versus match. Only claps, because that is polite.
static func loser(seat: String, team: String, cast: Array[String]) -> Cheerer:
	var size := PartLibrary.find(seat).body_scale
	var person: String = "little_" + team if seat == "little_guy" else cast[Crew.SEATS.find(seat)]
	var model := PersonModel.new(person, size)
	if seat != "little_guy":
		model.add_child(Clothes.new(model, person))
	return Cheerer.new(model, size, CheerPose.Way.CLAP, size * 9.0)


## A rival you beat on the way here. They take it well.
static func rival(member: String, number: int) -> Cheerer:
	var size := PartLibrary.find("driver").body_scale
	var model := RivalKind.model_of(member, size)
	model.hold("")
	return Cheerer.new(model, size, CheerPose.Way.values()[number % 4], number * 2.3)


## Which way they stand, in radians.
func face(way: float) -> void:
	_facing = way


func _process(delta: float) -> void:
	_pose.go_on(delta)
	_model.pose(_pose.places(_plan))
	_model.position.y = _pose.rise()
	rotation.y = _facing + _pose.turn()
