class_name Crew
## Makes the people for a team. Each team has its own models in players/people.


static func person(team: String, def: PartDef, is_little: bool) -> PersonModel:
	var model := PersonModel.new(("little_" if is_little else "driver_") + team, def.body_scale)
	if is_little:
		model.add_to_head(Crown.new())
	return model
