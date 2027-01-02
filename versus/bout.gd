class_name Bout
extends RefCounted
## Remembers a versus match between its rounds: the score, and both carts. Duel does the same for the game
## against the computer. Only the host has one that is on. What each team owns is in Duel.shops.

## Round wins that win the match.
const WINS := 3
## What each team starts with, and the cash both get before every next round, won or lost.
const START := {"cash": 60, "wood": 24, "metal": 16}
const PAY := 60
const CART := "Box"
## After this many rounds in a row in which nobody fell, both Little Guys hold on less well, by this much more
## each time.
const DRAWS := 2
const LOOSER := 0.6
## Instead of a place from Level.ORDER: another one each round.
const ANYWHERE := -1
## Electrical scrap gets less rare as if you beat this many rivals each round.
const RIVALS_A_ROUND := 4

## You chose versus in the menu, and didn't go back yet.
var is_on := false
## A match is going on. Otherwise everyone is in the lobby.
var is_playing := false
var round_number := 1
## Round wins by team.
var score := {Teams.BLUE: 0, Teams.RED: 0}
## Draws in a row in which both Little Guys held on. When both fell, looser seats would only make both fall
## again, and the match would never end.
var draws := 0
## The host's choice: a number in Level.ORDER, or ANYWHERE. And where this round is.
var place := 0
var here := 0
## Both carts as they are now, by team.
var plans := {}
## Who plays each side. See Crew.casts.
var casts := {Teams.BLUE: [] as Array[String], Teams.RED: [] as Array[String]}
var rng := RandomNumberGenerator.new()

var _shops: Dictionary


func _init(shops: Dictionary) -> void:
	_shops = shops
	rng.randomize()
	start_over()


## Everything fresh and equal.
func start_over() -> void:
	is_playing = false
	round_number = 1
	draws = 0
	score = {Teams.BLUE: 0, Teams.RED: 0}
	for team: String in Teams.BOTH:
		plans[team] = StarterCarts.plan(CART)
	pick_place()


func begin() -> void:
	start_over()
	for team: String in Teams.BOTH:
		var fresh := Shop.new()
		fresh.pile = START.duplicate()
		_shops[team].unpack(fresh.pack())
	_restock()
	is_playing = true


func pick_place() -> void:
	here = rng.randi() % Level.ORDER.size() if place == ANYWHERE else place


func has_both() -> bool:
	return casts.values().all(func(cast: Array[String]) -> bool: return not cast.is_empty())


## After a crash: counts it, patches up what is left of both carts, and pays both teams the same.
func next_round(last: CrashRun) -> void:
	draws = draws + 1 if last.blue.has_little_guy() and last.red.has_little_guy() else 0
	score = score_after(last)
	round_number += 1
	for team: String in Teams.BOTH:
		plans[team] = PatchUp.of(last.cart_of(team), rng).plan
		_shops[team].earn({"cash": PAY}, "")
	_restock()
	pick_place()


static func score_after(run: CrashRun) -> Dictionary:
	var now: Dictionary = run.setup.versus.score.duplicate()
	var winner := Standings.winner(run)
	if winner:
		now[winner] += 1
	return now


## The team that won the whole match, or "" while it goes on.
static func champion(now: Dictionary) -> String:
	for team: String in Teams.BOTH:
		if now[team] >= WINS:
			return team
	return ""


## Someone alone against two or three gets that many times as much for their scrap.
func shares() -> Dictionary:
	var sizes := {}
	for team: String in Teams.BOTH:
		sizes[team] = maxi(Crew.seats_of(casts[team]).size(), 1)
	return {
		Teams.BLUE: maxi(sizes.red / sizes.blue, 1),
		Teams.RED: maxi(sizes.blue / sizes.red, 1),
	}


## How firmly both Little Guys hold on, 1 as always.
func grip() -> float:
	return pow(LOOSER, maxi(draws - DRAWS + 1, 0))


func make_run() -> CrashRun:
	var setup := RunSetup.new()
	setup.casts = casts.duplicate(true)
	for team: String in Teams.BOTH:
		CrewSeats.fit_seats(plans[team], Crew.seats_of(casts[team]))
		plans[team][PlanTree.find_type(plans[team], "little_guy")].hold = grip()
		setup.gear[team] = GearTrade.by_seat(_shops[team], casts[team])
	setup.blue_plan = plans.blue
	setup.red_plan = plans.red
	setup.beaten = here * Level.RIVALS_EACH
	setup.electrical = RivalCarts.electrical_share((round_number - 1) * RIVALS_A_ROUND)
	setup.cargo_seed = rng.randi()
	setup.luck_seed = rng.randi()
	var winner := champion(score)
	setup.is_party = winner != ""
	setup.versus = {
		score = score.duplicate(), shares = shares(), champion = winner, draws = draws, round = round_number}
	var run := CrashRun.new(setup)
	# The friends' keys come in through HostFeed.
	run.pilots.blue = KeyboardPilot.new()
	return run


func pack() -> Dictionary:
	return {
		score = score, round_number = round_number, draws = draws, place = place, here = here,
		blue = PlannedPart.to_rows(plans.blue), red = PlannedPart.to_rows(plans.red),
		shops = [_shops.blue.pack(), _shops.red.pack()],
	}


## Goes on with a match that pack() wrote down.
func unpack(from: Dictionary) -> void:
	for what: String in ["score", "round_number", "draws", "place", "here"]:
		set(what, from[what])
	for number in 2:
		var team: String = Teams.BOTH[number]
		plans[team] = PlannedPart.from_rows(from[team])
		_shops[team].unpack(from.shops[number])
	is_playing = true


## Both teams get the same special buys.
func _restock() -> void:
	var same := rng.randi()
	for team: String in Teams.BOTH:
		var luck := RandomNumberGenerator.new()
		luck.seed = same
		_shops[team].restock(luck)
