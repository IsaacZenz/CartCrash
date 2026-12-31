class_name RunCodec
## Turns a run's setup, and the words that go with it, into something that can be sent.


static func pack(setup: RunSetup, duel: Duel) -> Dictionary:
	return {
		player = _pack_plan(setup.player_plan), rival = _pack_plan(setup.rival_plan), rival_x = setup.rival_x,
		cargo_size = setup.cargo_size, cargo_seed = setup.cargo_seed,
		run_number = duel.run_number, rivals_beaten = duel.rivals_beaten, note = duel.note,
		cart_name = duel.cart_name, rival_name = duel.rival_name,
	}


## Also copies the words into `duel`.
static func unpack(run: Dictionary, duel: Duel) -> RunSetup:
	duel.run_number = run.run_number
	duel.rivals_beaten = run.rivals_beaten
	duel.note = run.note
	duel.cart_name = run.cart_name
	duel.rival_name = run.rival_name
	var setup := RunSetup.new()
	setup.player_plan = _unpack_plan(run.player)
	setup.rival_plan = _unpack_plan(run.rival)
	setup.rival_x = run.rival_x
	setup.cargo_size = run.cargo_size
	setup.cargo_seed = run.cargo_seed
	return setup


static func _pack_plan(plan: Array[PlannedPart]) -> Array:
	return plan.map(func(part: PlannedPart) -> Array:
		return [part.type, part.at, part.parent, part.tilt, part.health, part.hold])


static func _unpack_plan(rows: Array) -> Array[PlannedPart]:
	var plan := PlannedPart.from_rows(rows)
	for i in rows.size():
		plan[i].tilt = rows[i][3]
		plan[i].health = rows[i][4]
		plan[i].hold = rows[i][5]
	return plan
