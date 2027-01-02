class_name Bout
extends RefCounted
## Remembers a versus duel between its rounds: the score, and the carts. Duel does the same for the game
## against the computer. Only the host has one that is on.

## Round wins that win the whole duel.
const WINS := 3

## You chose versus in the menu, and didn't go back yet.
var is_on := false
## Round wins by team.
var score := {}
## Which of ReadyCarts each side has, by team.
var carts := {Teams.BLUE: 0, Teams.RED: 0}
## Who plays each side. See Crew.casts.
var casts := {Teams.BLUE: [] as Array[String], Teams.RED: [] as Array[String]}
var rng := RandomNumberGenerator.new()

## What is left of both carts after a round where both Little Guys held on. Empty when they start whole.
var _battered := {}


func start() -> void:
	is_on = true
	start_over()


## A new friend, or the next duel, starts at nothing to nothing.
func start_over() -> void:
	score = {Teams.BLUE: 0, Teams.RED: 0}
	_battered = {}


## Once someone's Little Guy is off, everybody gets a whole cart. Until then the same two carts go again, dents
## and loose Little Guys included, so it can't stay undecided for long. Carts that missed each other go
## again too.
func next_round(last: CrashRun) -> void:
	score = score_after(last)
	if champion(score):
		start_over()
		return
	_battered = {}
	if last.blue.has_little_guy() and last.red.has_little_guy():
		for team: String in Teams.BOTH:
			_battered[team] = PatchUp.of(last.cart_of(team), rng).plan


static func score_after(run: CrashRun) -> Dictionary:
	var now: Dictionary = run.setup.versus.score.duplicate()
	var winner := Standings.winner(run)
	if winner:
		now[winner] += 1
	return now


## The team that won the whole duel, or "" while it goes on.
static func champion(now: Dictionary) -> String:
	for team: String in Teams.BOTH:
		if now[team] >= WINS:
			return team
	return ""


## Nobody gets to swap a battered cart for a whole one.
func can_choose() -> bool:
	return _battered.is_empty()


func choose_next(team: String) -> void:
	carts[team] = (carts[team] + 1) % ReadyCarts.NAMES.size()


## Until a friend is in, the computer's people sit on the red cart, and nobody can start.
func make_run() -> CrashRun:
	var setup := RunSetup.new()
	setup.casts = casts.duplicate(true)
	setup.blue_plan = _plan_of(Teams.BLUE)
	setup.red_plan = _plan_of(Teams.RED)
	setup.versus = {
		score = score.duplicate(), carts = carts.duplicate(), can_choose = can_choose()}
	var run := CrashRun.new(setup)
	# The friend's keys come in through HostFeed.
	run.pilots.blue = KeyboardPilot.new()
	return run


func _plan_of(team: String) -> Array[PlannedPart]:
	return _battered[team] if _battered else ReadyCarts.plan(ReadyCarts.NAMES[carts[team]])
