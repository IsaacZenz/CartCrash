class_name RunCodec
## Turns a run's setup, and the words that go with it, into something that can be sent.


static func pack(setup: RunSetup, duel: Duel) -> Dictionary:
	return {
		blue = PlannedPart.to_rows(setup.blue_plan),
		red = PlannedPart.to_rows(setup.red_plan), red_x = setup.red_x,
		cargo_size = setup.cargo_size, cargo_seed = setup.cargo_seed, luck_seed = setup.luck_seed, prize = setup.prize,
		electrical = setup.electrical, at_stake = setup.at_stake,
		casts = setup.casts, gear = setup.gear, rivals = setup.rivals, trick = setup.trick, beaten = setup.beaten,
		is_party = setup.is_party, versus = setup.versus,
		run_number = duel.run_number, rivals_beaten = duel.rivals_beaten,
		cart_name = duel.cart_name, rival_name = duel.rival_name, shop = duel.shop.pack(),
	}


## Also copies the words into `duel`.
static func unpack(run: Dictionary, duel: Duel) -> RunSetup:
	duel.run_number = run.run_number
	duel.rivals_beaten = run.rivals_beaten
	duel.cart_name = run.cart_name
	duel.rival_name = run.rival_name
	duel.shop.unpack(run.shop)
	var setup := RunSetup.new()
	setup.blue_plan = PlannedPart.from_rows(run.blue)
	setup.red_plan = PlannedPart.from_rows(run.red)
	setup.red_x = run.red_x
	setup.cargo_size = run.cargo_size
	setup.cargo_seed = run.cargo_seed
	setup.luck_seed = run.luck_seed
	setup.prize = run.prize
	setup.electrical = run.electrical
	setup.at_stake = run.at_stake
	setup.beaten = run.beaten
	setup.trick = run.trick
	setup.is_party = run.is_party
	setup.versus = run.versus
	for team: String in run.casts:
		setup.casts[team].assign(run.casts[team])
	setup.gear = run.gear
	setup.rivals.assign(run.rivals)
	return setup
