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
## Your team's materials, and what the stand sells.
var shop := Shop.new()
## What each team owns in a versus match. Blue's is the one above. Only the host uses red's.
var shops := {Teams.BLUE: shop, Teams.RED: Shop.new()}
## Gives both sides the same cart and start. Only the automatic test uses this.
var is_mirrored := false
## Who plays on your cart. See Crew.cast.
var cast: Array[String] = [Crew.PLAYABLE.keys()[0]]
## The kinds of rivals that may be on the next cart, by name from rivals/kinds, the newest one last.
## Empty means whoever the level has, see Level.kinds().
var rival_kinds: Array[String] = []
## Who rides on the rival's cart now. See RunSetup.rivals.
var rivals: Array[String] = []
## What is special about the rival's cart, see LevelCarts. "" for nothing.
var trick := ""
## Every rival has this cart from CartBook, or "none" for a plain one. Only tests use it.
var only_rival := ""
## Rivals beaten when a new game starts. Only tests change this.
var first_rival := 0
## Your team just beat the game. Over as soon as you build again.
var is_party := false
var rng := RandomNumberGenerator.new()

var _new_rival_plan: Array[PlannedPart] = []
## Carts you met already, so the same one doesn't come back soon.
var _met: Array[String] = []


## A clean cart and a new rival.
func start_over() -> void:
	player_plan = StarterCarts.plan(cart_name)
	rivals_beaten = first_rival
	is_party = false
	_open_stand()
	_meet_rival()


## A clean cart, and back to the first rival of this place.
func give_up() -> void:
	player_plan = StarterCarts.plan(cart_name)
	go_to(level().first_here())


## `may_win` is for a test game, where skipping the last place shows how winning looks.
func skip_place(may_win := false) -> void:
	var is_last := level().is_last_place()
	go_to(level().first_here() + Level.RIVALS_EACH)
	is_party = may_win and is_last


## A new rival, as if you beat this many.
func go_to(beaten: int) -> void:
	is_party = false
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
	player_plan = PatchUp.of(last.blue, rng).plan
	shop.restock(rng)
	if last.is_won():
		is_party = Ceremony.is_earned(last)
		rivals_beaten += 1
		_meet_rival()
		return
	run_number += 1
	rival_plan = PatchUp.of(last.red, rng).plan if rival_keeps_damage else _new_rival_plan


func make_run() -> CrashRun:
	var run := CrashRun.new(_make_setup())
	run.pilots.blue = KeyboardPilot.new()
	run.pilots.red = RivalPilot.new(run.blue, rng.randf_range(-0.9, 0.9))
	run.pilots.red.course = run.course
	run.pilots.red.keeps_pace = true
	return run


func _make_setup() -> RunSetup:
	CrewSeats.fit_seats(player_plan, Crew.seats_of(cast))
	var setup := RunSetup.new()
	setup.casts.blue = cast.duplicate()
	setup.gear = {Teams.BLUE: GearTrade.by_seat(shop, cast)}
	setup.beaten = rivals_beaten
	setup.is_party = is_party
	setup.blue_plan = player_plan
	setup.red_plan = rival_plan
	setup.rivals = rivals.duplicate()
	setup.trick = trick
	setup.red_x = 0.0 if is_mirrored else rng.randf_range(-2.5, 2.5)
	setup.cargo_size = _cargo_size()
	setup.cargo_seed = rng.randi()
	setup.luck_seed = rng.randi()
	setup.prize = mini(PRIZE + PRIZE_STEP * rivals_beaten, MOST_PRIZE)
	if level().is_boss:
		setup.prize *= BOSS_PRIZE
	setup.at_stake = Purse.at_stake(shop.pile.get("cash", 0))
	setup.electrical = RivalCarts.electrical_share(rivals_beaten)
	return setup


## The first crash against a rival pays best, so nobody keeps an easy one around.
func _cargo_size() -> int:
	return maxi(MOST_CARGO - (run_number - 1) * 2, LEAST_CARGO)


func _meet_rival() -> void:
	var size := RivalCast.crew_size(rivals_beaten, Crew.seats_of(cast).size())
	rivals = RivalCast.make(rng, size, rival_kinds if rival_kinds else level().kinds())
	var rival := PracticeCart.make(size)
	if only_rival or not PracticeCart.is_for(level()):
		rival = LevelCarts.make(rng, size, level(), only_rival if only_rival else CartBook.pick(rng, level(), _met))
	rival_name = rival.name
	trick = rival.trick
	_new_rival_plan = rival.plan
	if is_mirrored:
		rival_name = cart_name
		trick = ""
		_new_rival_plan = StarterCarts.plan(cart_name)
	rival_plan = _new_rival_plan
	run_number = 1
