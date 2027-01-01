class_name Duel
extends RefCounted
## Remembers the fight between runs: both carts' plans, which rival, and how many runs.

const MOST_CARGO := 7
const LEAST_CARGO := 2
## Cash for beating the first rival, how much more each next one pays, and the most.
const PRIZE := 50
const PRIZE_STEP := 8
const MOST_PRIZE := 200
## A boss pays this many times as much.
const BOSS_PRIZE := 2

var cart_name := "Box"
var rival_name := ""
## The rival is good as new each run. That is a "for now" decision, so K switches it
## while playing: on means the rival comes back as battered as you left it.
var rival_keeps_damage := false
var run_number := 1
var rivals_beaten := 0
var player_plan: Array[PlannedPart] = []
var rival_plan: Array[PlannedPart] = []
## What was added to your cart since the last run.
var note := ""
## Your team's materials, and what the stand sells.
var shop := Shop.new()
## Gives both sides the same cart and start. Only the automatic test uses this.
var is_mirrored := false
## Who plays on your cart. See Crew.cast.
var cast: Array[String] = [Crew.PLAYABLE.keys()[0]]
## The kinds of rivals that may be on the next cart, by name from rivals/kinds, the newest one last.
## Empty means whoever the level has, see Level.kinds().
var rival_kinds: Array[String] = []
## Who rides on the rival's cart now. See RunSetup.rivals.
var rivals: Array[String] = []
## Rivals beaten when a new game starts. Only tests change this.
var first_rival := 0
var rng := RandomNumberGenerator.new()

var _new_rival_plan: Array[PlannedPart] = []


## A clean cart and a new rival.
func start_over() -> void:
	player_plan = StarterCarts.plan(cart_name)
	rivals_beaten = first_rival
	note = ""
	_open_stand()
	_meet_rival()


## A clean cart, and back to the first rival of this place.
func give_up() -> void:
	player_plan = StarterCarts.plan(cart_name)
	note = ""
	go_to(level().first_here())


func skip_place() -> void:
	go_to(level().first_here() + Level.RIVALS_EACH)


## A new rival, as if you beat this many.
func go_to(beaten: int) -> void:
	rivals_beaten = beaten
	_meet_rival()


func level() -> Level:
	return Level.new(rivals_beaten)


func _open_stand() -> void:
	if shop.specials.is_empty():
		shop.restock(rng)


## Gets both carts ready for another run. Broken parts stay broken, so carts get
## stranger every time.
func next_run(last: CrashRun) -> void:
	var patch := PatchUp.of(last.player, rng)
	player_plan = patch.plan
	note = _describe(patch.added)
	shop.restock(rng)
	if last.is_won():
		rivals_beaten += 1
		_meet_rival()
		return
	run_number += 1
	rival_plan = PatchUp.of(last.rival, rng).plan if rival_keeps_damage else _new_rival_plan


func make_run() -> CrashRun:
	var run := CrashRun.new(_make_setup())
	run.player_pilot = KeyboardPilot.new()
	run.rival_pilot = AimingPilot.new(run.player, rng.randf_range(-0.9, 0.9))
	run.rival_pilot.course = run.course
	run.rival_pilot.keeps_pace = true
	return run


func _make_setup() -> RunSetup:
	CrewSeats.fit_seats(player_plan, Crew.seats_of(cast))
	var setup := RunSetup.new()
	setup.cast = cast.duplicate()
	setup.gear = {"blue": GearTrade.by_seat(shop, cast)}
	setup.beaten = rivals_beaten
	setup.player_plan = player_plan
	setup.rival_plan = rival_plan
	setup.rivals = rivals.duplicate()
	setup.rival_x = 0.0 if is_mirrored else rng.randf_range(-2.5, 2.5)
	setup.cargo_size = _cargo_size()
	setup.cargo_seed = rng.randi()
	setup.prize = mini(PRIZE + PRIZE_STEP * rivals_beaten, MOST_PRIZE)
	if level().is_boss:
		setup.prize *= BOSS_PRIZE
	setup.at_stake = Purse.at_stake(shop.pile.get("cash", 0))
	setup.electrical = RivalCarts.electrical_share(rivals_beaten)
	return setup


func _describe(added: Array[String]) -> String:
	if added.is_empty():
		return "Nothing needed replacing"
	var counts := {}
	for type in added:
		var title := PartLibrary.find(type).name_shown()
		counts[title] = counts.get(title, 0) + 1
	var words := counts.keys().map(func(title: String) -> String: return "%d %s" % [counts[title], title])
	return "Free replacements: " + ", ".join(words)


## The first crash against a rival pays best, so nobody keeps an easy one around.
func _cargo_size() -> int:
	return maxi(MOST_CARGO - (run_number - 1) * 2, LEAST_CARGO)


func _meet_rival() -> void:
	var size := RivalCast.crew_size(rivals_beaten, Crew.seats_of(cast).size())
	rivals = RivalCast.make(rng, size, rival_kinds if rival_kinds else level().kinds())
	var rival := LevelCarts.make(rng, size, level())
	rival_name = rival.name
	_new_rival_plan = rival.plan
	if is_mirrored:
		rival_name = cart_name
		_new_rival_plan = StarterCarts.plan(cart_name)
	rival_plan = _new_rival_plan
	run_number = 1
