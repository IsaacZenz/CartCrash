class_name RunCodec
## Turns a run's setup, and the words that go with it, into something that can be sent.


static func pack(setup: RunSetup, duel: Duel) -> Dictionary:
	return {
		player = PlannedPart.to_rows(setup.player_plan),
		rival = PlannedPart.to_rows(setup.rival_plan), rival_x = setup.rival_x,
		cargo_size = setup.cargo_size, cargo_seed = setup.cargo_seed, prize = setup.prize,
		electrical = setup.electrical, at_stake = setup.at_stake,
		cast = setup.cast, gear = setup.gear, rivals = setup.rivals, trick = setup.trick, beaten = setup.beaten,
		is_party = setup.is_party,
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
	setup.player_plan = PlannedPart.from_rows(run.player)
	setup.rival_plan = PlannedPart.from_rows(run.rival)
	setup.rival_x = run.rival_x
	setup.cargo_size = run.cargo_size
	setup.cargo_seed = run.cargo_seed
	setup.prize = run.prize
	setup.electrical = run.electrical
	setup.at_stake = run.at_stake
	setup.beaten = run.beaten
	setup.trick = run.trick
	setup.is_party = run.is_party
	setup.cast.assign(run.cast)
	setup.gear = run.gear
	setup.rivals.assign(run.rivals)
	return setup
