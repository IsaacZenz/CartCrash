class_name Crew
## Makes the people for a team. Models are in players/people, named after the seat and team.


static func person(team: String, def: PartDef, is_little: bool) -> PersonModel:
	var seat := "little" if is_little else def.resource_path.get_file().get_basename()
	var model := PersonModel.new("%s_%s" % [seat, team], def.body_scale)
	if is_little:
		model.add_to_head(Crown.new())
	return model
