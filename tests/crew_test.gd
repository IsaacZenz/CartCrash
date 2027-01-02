class_name CrewTest
extends PretendPlayer
## Checks carts with up to four people: everyone gets a seat and something to do, and keeps their
## place when someone else leaves.
## godot --headless --fixed-fps 60 -- --crew

const SECOND := Vector3(0, 0.17, 0.4)


static func from_command_line(game: Node) -> CrewTest:
	return CrewTest.new(game) if "--crew" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	seed(1)
	await _wait(5)
	_check_roster()
	_check_seats()
	_check_leaving()
	_check_wheel_edit()
	_check_jobs()
	_check_undo()
	await _check_run()
	_finish("CREW")


func _check_roster() -> void:
	var people := Crew.PLAYABLE.keys()
	var roster := Roster.new()
	for id: int in [20, 30, 40]:
		roster.join(id)
	_expect(roster.pick(20, people[3]), "in a full game you can still take someone nobody chose")
	_expect(roster.person_of(40) == people[1], "whoever had them gets yours")
	_expect(not roster.pick(40, people[3]) and roster.taker_of(people[3], 40) == 20, "but now they are taken")
	roster.leave(20)
	_expect(roster.seat_of(30) == "passenger_2" and roster.cast()[1] == "", "others keep their seat")
	_expect(Crew.seats_of(roster.cast()) == ["driver", "passenger_2", "passenger_3"], "the seat stays empty")
	var copy := Roster.new()
	copy.unpack(roster.pack())
	_expect(copy.cast() == roster.cast() and copy.seat_of(40) == "passenger_3", "friends see the same")
	roster.join(50)
	_expect(roster.seat_of(50) == "passenger", "until someone else joins")
	_check_wheel(roster)


func _check_wheel(roster: Roster) -> void:
	roster.take_seat(40, Crew.DRIVER)
	_expect(roster.seat_of(40) == "driver" and roster.seat_of(Roster.HOST) == "passenger_3", "a friend can drive")
	_expect(roster.seat_of(30) == "passenger_2" and roster.seat_of(50) == "passenger", "and only those two swap seats")
	roster.leave(30)
	_expect(roster.seat_of(40) == "driver", "the driver stays when another friend leaves")
	roster.leave(40)
	_expect(roster.seat_of(Roster.HOST) == "driver", "and when the driver leaves, the host drives")


func _check_seats() -> void:
	for cart_name in StarterCarts.NAMES:
		var plan := StarterCarts.plan(cart_name)
		CrewSeats.fit(plan, 4)
		var check := CartCheck.of(plan)
		print(cart_name, " with four: ", check.weight, " kg ", check.warnings)
		_expect(PlanTree.passengers(plan).size() == 3 and PlanTree.is_sound(plan), cart_name + " seats four")
		_expect(not check.is_unbalanced, "and stays upright")
		for i in plan.size():
			for j in i:
				if FitRules.is_person(plan[i]) and FitRules.is_person(plan[j]):
					var is_free := not FitRules._overlap(plan[i], plan[j])
					_expect(is_free, "%s and %s don't share a spot" % [plan[i].type, plan[j].type])
		var before := plan.size()
		CrewSeats.fit(plan, 1)
		_expect(PlanTree.passengers(plan).is_empty() and plan.size() == before - 6, "and they all get off again")
		_expect(plan[9].at == StarterCarts.BASE[9][1], "with the driver back in the middle")


func _check_leaving() -> void:
	var plan := StarterCarts.plan("Box")
	CrewSeats.fit(plan, 4)
	ControlSeat.settle(plan)
	Swaps.put_panel(plan, _seat(plan, "passenger_2"))
	_expect(_seat(plan, "control_panel") == _seat(plan, "passenger_2"), "you choose who gets the panel")
	var third := plan[_seat(plan, "passenger_3")].at
	CrewSeats.fit_seats(plan, ["driver", "passenger", "passenger_3"] as Array[String])
	_expect(plan[_seat(plan, "passenger_3")].at == third, "nobody else moves when one leaves")
	_expect(_seat(plan, "control_panel") == _seat(plan, "passenger"), "another friend gets the panel")
	DriverSeat.attach(plan, _seat(plan, "passenger"))
	_expect(_seat(plan, "control_panel") == _seat(plan, "passenger"), "and keeps it after swapping with the driver")
	_expect(PlanTree.is_sound(plan), "the cart can be built")


## The steering wheel makes a friend the driver, also on a platform, which then stands still.
func _check_wheel_edit() -> void:
	var blueprint := Blueprint.new(StarterCarts.plan("Box"))
	var plan := blueprint.plan
	blueprint.change_crew(["driver", "passenger"] as Array[String])
	var given: Array[String] = []
	blueprint.wheel_given.connect(func(seat: String) -> void: given.append(seat))
	var wheel := plan[DriverSeat.find_wheel(plan)].id
	var seat := plan[_seat(plan, "passenger")]
	_expect(blueprint.apply(["move", wheel, seat.at, Vector3.ZERO, seat.id]), "a friend's seat can have the wheel")
	_expect(blueprint.apply(["undo"]) and given == ["passenger", "passenger"], "and undo trades back")
	blueprint.apply(["add", "iron_swivel", SECOND, Vector3.ZERO, plan[0].id])
	blueprint.apply(["add", "bucket", SECOND + Vector3(0, 0.25, 0), Vector3.ZERO, plan[-1].id])
	seat = plan[_seat(plan, "passenger")]
	_expect(SwivelPlatform.under(plan, plan.find(seat)) >= 0, "the friend sits on a platform")
	_expect(blueprint.apply(["move", wheel, seat.at, Vector3.ZERO, seat.id]), "which can have the wheel too")
	_expect(SwivelPlatform.warnings(plan).size() > 0, "with a warning that it won't turn")


## One at the panel, two on platforms.
func _check_jobs() -> void:
	var plan := StarterCarts.plan("Box")
	CrewSeats.fit(plan, 4)
	Swaps.put_panel(plan, _seat(plan, "passenger"))
	plan = SwivelTest.add_turret(plan)
	_expect(_seat(plan, "control_panel") == _seat(plan, "passenger"), "the friend at the panel stays there")
	_expect(plan[_seat(plan, "passenger_2")].type == "stool", "another one goes on the platform")
	var blueprint := Blueprint.new(plan)
	blueprint.apply(["add", "wooden_swivel", SECOND + Vector3.UP * 1.5, Vector3.ZERO, blueprint.plan[0].id])
	var top := blueprint.plan[-1]
	blueprint.apply(["add", "stool", top.at + Vector3.UP * 0.4, Vector3.ZERO, top.id])
	plan = blueprint.plan
	_expect(SwivelPlatform.under(plan, PlanTree.find_type(plan, "passenger_3")) == plan.find(top), "a second platform")
	var cart := Cart.new(plan, "blue", Color.WHITE, _game.run.context)
	cart.leans = {"passenger_2": 1.0, "passenger_3": -1.0}
	for i in 10:
		cart.swivel.turn(0.02)
	var turned := {}
	for part in cart.parts:
		turned[part.type] = part.tilt.y
	_expect(turned.passenger_2 < -0.1 and turned.passenger_3 > 0.1, "each turns their own: %s" % turned)
	_expect(turned.passenger == 0.0 and turned.driver == 0.0, "and nobody else's")
	_expect(cart.triggers.operator() == "passenger", "the one at the panel fires")
	cart.free()


func _check_undo() -> void:
	var blueprint := Blueprint.new(StarterCarts.plan("Box"))
	blueprint.apply(["add", "plank", Vector3(0, 1.6, 0), Vector3.ZERO, blueprint.plan[0].id])
	blueprint.change_crew(Crew.SEATS)
	var ids := blueprint.plan.map(func(part: PlannedPart) -> int: return part.id)
	_expect(0 not in ids and PlanTree.find_type(blueprint.plan, "plank") > 0, "joining while building keeps the cart")
	_expect(not blueprint.apply(["undo"]), "and undo can't throw anyone off")


## A whole run with four, and everyone gets up in a place of their own.
func _check_run() -> void:
	_game.duel.cast.assign(Crew.PLAYABLE.keys().slice(-4))
	_game.start_over()
	var run: CrashRun = _game.run
	run.pilots.blue = AimingPilot.new(run.red, 0.0)
	run.scavenge_time = 8.0
	run.scavenge.bots = Crew.SEATS
	await _shoot("ready")
	_game.start_ride()
	while run.phase != CrashRun.Phase.SCAVENGE:
		await _wait(1)
	var mine := run.crowd.walkers.filter(func(walker: Walker) -> bool: return walker.is_mine())
	_expect(mine.size() == 4, "all four are on their feet")
	for walker: Walker in mine:
		for other: Walker in mine:
			var gap := walker.position.distance_to(other.position)
			_expect(walker == other or gap > 0.5, "not on top of each other: %.1f m" % gap)
	await _wait(30)
	await _shoot("on_foot")
	while run.phase != CrashRun.Phase.RESULT:
		await _wait(1)
	_game.next_run()
	_expect(PlanTree.passengers(_game.duel.player_plan).size() == 3, "and all four get back on")


func _seat(plan: Array[PlannedPart], type: String) -> int:
	return plan[PlanTree.find_type(plan, type)].parent
