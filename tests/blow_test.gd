class_name BlowTest
extends PretendPlayer
## Checks what each kind of blow does to a cart, and what CartDamage.apply() says about it.
## godot --headless --fixed-fps 60 -- --blows

var _cart: Cart
## Indexes of parts on the Box: the wall at the front, what it is stuck to, and the people.
var _wall: int
var _base: int
var _driver: int
var _little: int


static func from_command_line(game: Node) -> BlowTest:
	return BlowTest.new(game) if "--blows" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	seed(1)
	await _wait(5)
	for check: Callable in [_check_impact, _check_jolt, _check_cut, _check_rope, _check_smash, _check_together]:
		_put_cart()
		await check.call()
		_clear_road([_cart])
		await _wait(2)
	_finish("BLOWS")


func _put_cart() -> void:
	var plan := StarterCarts.plan("Box")
	_cart = Cart.new(plan, "blue", Teams.BLUE_TRIM, _game.run.context)
	_cart.freeze = true
	_game.add_child(_cart)
	_wall = PlanTree.find_type(plan, "low_board")
	_base = _cart.parts[_wall].parent
	_driver = PlanTree.find_type(plan, "driver")
	_little = PlanTree.find_type(plan, "little_guy")


func _blow(index: int, kind: Blow.Kind, load: float) -> Blow:
	return Blow.new(_cart, index, kind, "test", load, 5.0)


func _check_impact() -> void:
	var wall := _cart.parts[_wall]
	var result := CartDamage.apply(_blow(_wall, Blow.Kind.IMPACT, wall.strength * CartPart.WEAR_FROM))
	_expect(result.wear == 0.0 and result.lost.is_empty(), "a part holds a knock that it is strong enough for")
	_cart.parts[_base].strength = wall.strength
	result = CartDamage.apply(_blow(_wall, Blow.Kind.IMPACT, wall.strength))
	var each := (1.0 - CartPart.WEAR_FROM) * CartPart.WEAR
	_expect(is_equal_approx(wall.health, 1.0 - each), "a harder one wears it: %.3f" % wall.health)
	_expect(is_equal_approx(_cart.parts[_base].health, 1.0 - each), "and the part behind it")
	_expect(is_equal_approx(result.wear, each * 2.0), "the wear of both is in the result: %.3f" % result.wear)


func _check_jolt() -> void:
	var rider := _cart.parts[_little]
	var result := CartDamage.apply(_blow(_little, Blow.Kind.JOLT, rider.strength * 10.0))
	_expect(result.lost == [_little] and rider.attached, "a jolt throws someone off, but not during the step")
	_expect(_cart.parts[rider.parent].health == 1.0, "and their seat doesn't feel it")
	await _wait(1)
	_expect(not rider.attached, "right after it they are off")


func _check_cut() -> void:
	var wall := _cart.parts[_wall]
	var cut := _blow(_wall, Blow.Kind.CUT, wall.strength)
	cut.bite = 0.25
	var result := CartDamage.apply(cut)
	_expect(is_equal_approx(wall.health, 0.75) and is_equal_approx(result.wear, 0.25), "a saw wears it bit by bit")
	_expect(_cart.parts[_base].health == 1.0, "and only what it touches")
	var arm := _blow(_driver, Blow.Kind.CUT, CartRiders.ARM_FORCE + 1.0)
	arm.bite = 0.01
	CartDamage.apply(arm)
	await _wait(1)
	_expect(_cart.arms_off.size() == 1, "it takes an arm off, however short it cuts")


func _check_rope() -> void:
	var pull := _blow(_driver, Blow.Kind.CUT, CartRiders.ARM_FORCE * 10.0)
	pull.bite = 0.01
	pull.spares_arms = true
	CartDamage.apply(pull)
	await _wait(1)
	_expect(_cart.arms_off.is_empty(), "a rope takes no arm off")


func _check_smash() -> void:
	var wall := _cart.parts[_wall]
	var takes := CartDamage.left_in(wall)
	var left := Smash.part(_cart, _wall, takes * 0.5, Vector3.FORWARD, 5.0, "test")
	_expect(left == 0.0 and is_equal_approx(wall.health, 0.5), "a part that holds a shot uses up all of its power")
	left = Smash.part(_cart, _wall, takes, Vector3.FORWARD, 5.0, "test")
	_expect(is_equal_approx(left, takes * 0.5) and not wall.attached, "one that doesn't is off right away")
	_expect(Smash.part(_cart, _wall, takes, Vector3.FORWARD, 5.0, "test") == 0.0, "what is off can't be hit")


## Two knocks in one hit, both hard enough to finish the same part.
func _check_together() -> void:
	_cart.parts[_wall].health = 0.01
	var chunks := []
	_cart.chunk_lost.connect(func(chunk: Debris) -> void: chunks.append(chunk))
	var blows: Array[Blow] = []
	for i in 2:
		blows.append(_blow(_wall, Blow.Kind.IMPACT, _cart.parts[_wall].strength))
	var result := CartDamage.apply_together(blows)
	await _wait(1)
	_expect(result.lost == [_wall] and chunks.size() == 1, "two blows at once break a part off once")
