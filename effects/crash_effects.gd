class_name CrashEffects
extends Node
## Sounds, sparks and slow motion for whatever happens in a run.

const DUST := Color("b8a383")
const BONE_WHITE := Color("fbf7ea")
const FEATHER := Color("f7f3ea")
const BONK := Color("ffd75e")
const GLASS := Color("bcd3da")
const SPARK := Color("ffb347")

var _run: CrashRun
var _sounds := Sounds.new()
var _slow_motion := SlowMotion.new()
var _gear := GearEffects.new(_sounds)
var _guns := GunEffects.new(_sounds)


func _ready() -> void:
	add_child(_slow_motion)
	add_child(_sounds)
	add_child(_gear)
	add_child(_guns)


func follow(run: CrashRun) -> void:
	_run = run
	_slow_motion.stop()
	_gear.follow(run)
	_guns.follow(run)
	run.crash_started.connect(_on_crash_started)
	run.decided.connect(_on_decided)
	run.crowd.swung.connect(func(_who: int, _club: bool) -> void: _sounds.play("swish", -8.0))
	run.crowd.bonked.connect(_on_bonked)
	run.crowd.grabbed.connect(func(_at: Vector3) -> void: _sounds.play("grab", -10.0))
	run.crowd.banked.connect(_on_banked)
	run.crowd.shots.shot.connect(func(_who: int, kind: String, _at: Vector3, _velocity: Vector3) -> void:
		_sounds.play(ShotKind.find(kind).sound, -6.0))
	run.crowd.shots.ended.connect(func(_number: int, at: Vector3) -> void:
		_run.add_child(Burst.new(at, SPARK, 8, 3.0, 0.04)))
	run.crowd.spoils.fell.connect(_on_spoils_fell)
	run.cargo.burst.connect(_on_cargo_burst)
	run.purse.spilled.connect(_on_cash_spilled)
	run.course.struck.connect(_on_obstacle_struck)
	run.coop.let_out.connect(func(_cart: Cart, _index: int, bird: Chicken) -> void: _ruffle(bird.position))
	run.coop.pecked.connect(_ruffle)
	for cart: Cart in [run.blue, run.red]:
		cart.crashed.connect(_on_hit)
		cart.bumped.connect(_on_hit)
		cart.part_broke.connect(_on_part_broke)
		cart.shattered.connect(_on_shattered.bind(cart))
		cart.rider_lost.connect(_on_rider_lost)
		cart.fired.connect(_on_fired)
		cart.sawed.connect(_on_sawed)
		cart.limb_lost.connect(_on_limb_lost)


## For the replay theatre. See SlowMotion.
func set_pace(pace: float) -> void:
	_slow_motion.set_pace(pace)


func _process(_delta: float) -> void:
	var is_riding := _run.phase == CrashRun.Phase.RIDE
	_sounds.set_rumble(Motion.speed(_run.mine()) if is_riding else 0.0)


func _on_hit(_at: Vector3, strength: float) -> void:
	_sounds.play("boom", linear_to_db(clampf(strength / 12.0, 0.15, 1.0)))


func _on_crash_started(at: Vector3) -> void:
	_slow_motion.start()
	_run.add_child(Dust.new(at, DUST, 34, 6.0, 1.3))


func _on_part_broke(at: Vector3, color: Color) -> void:
	_run.add_child(Burst.new(at, color, 14, 5.0, 0.06))
	_sounds.play("crack%d" % randi_range(1, 3), randf_range(-9.0, -3.0))


func _on_shattered(index: int, cart: Cart) -> void:
	var part := cart.parts[index]
	for color: Color in [part.color, FEATHER]:
		_run.add_child(Burst.new(cart.to_global(part.at), color, 16, 5.0, 0.05))
	_sounds.play("shatter", -3.0)


func _on_obstacle_struck(number: int, at: Vector3, _team: String) -> void:
	var def := _run.course.obstacle(number).def
	_sounds.play(def.sound, -3.0)
	_run.add_child(Dust.new(at, DUST, 10, 3.0, 0.8))
	if def.moves == ObstacleDef.Moves.STAYS:
		_run.add_child(Burst.new(at, GLASS, 30, 7.0, 0.07))
		_run.add_child(Burst.new(at, SPARK, 14, 6.0, 0.05))


func _ruffle(at: Vector3) -> void:
	_run.add_child(Burst.new(at + Vector3.UP * 0.3, FEATHER, 14, 2.5, 0.06))
	_sounds.play("cluck", -3.0)


func _on_fired(_number: int, part: CartPart) -> void:
	if part.def.push > 0.0:
		part.visual.add_child(Exhaust.new(part.def))
		if part.visual.has_node("Fan"):
			part.visual.add_child(FanSpin.new(part.visual.get_node("Fan"), part.def.burn))
	if part.def.lift > 0.0:
		part.visual.add_child(ScoopSwing.new(part))
	if not part.def.shot:
		_sounds.play("whoosh", -4.0)


func _on_sawed(at: Vector3) -> void:
	_run.add_child(Burst.new(at, SPARK, 7, 4.5, 0.03))
	_sounds.play("saw", -9.0)


func _on_cargo_burst(at: Vector3, color: Color) -> void:
	_run.add_child(Burst.new(at, color, 16, 5.0, 0.05))
	_run.add_child(Dust.new(at, DUST, 8, 2.5, 0.7))
	_sounds.play("crack%d" % randi_range(1, 3), -6.0)


func _on_cash_spilled(at: Vector3, _amount: int, _wads: Array[LooseScrap]) -> void:
	_run.add_child(Burst.new(at, ScrapLooks.MONEY, 24, 5.0, 0.07))


func _on_spoils_fell(_who: int, things: Array[LooseScrap]) -> void:
	if things[0].worth.has("cash"):
		_run.add_child(Burst.new(things[0].global_position, ScrapLooks.MONEY, 24, 5.0, 0.07))
	_sounds.play("crack%d" % randi_range(1, 3), -6.0)


func _on_rider_lost(_cart: Cart, is_little_guy: bool, _ragdoll: Ragdoll) -> void:
	if is_little_guy:
		_sounds.play("yelp", -4.0)


func _on_limb_lost(at: Vector3, _limb: String) -> void:
	_sounds.play("pop")
	_run.add_child(Burst.new(at, BONE_WHITE, 10, 4.0, 0.09))


func _on_decided(_crashed: bool) -> void:
	_sounds.play("win" if _run.is_won() else "lose", -6.0)


func _on_bonked(at: Vector3, strength: float) -> void:
	_sounds.play("bonk", linear_to_db(clampf(strength, 0.3, 1.0)))
	_run.add_child(Burst.new(at + Vector3.UP * 0.4, BONK, 8, 3.5, 0.05))


func _on_banked(team: String, _bodies: Array, _amount: Dictionary, _perfect: String) -> void:
	_sounds.play("bank", -4.0 if team == Teams.mine else -16.0)
