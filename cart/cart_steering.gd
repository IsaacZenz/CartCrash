class_name CartSteering
## What happens between the driver's hands and the wheels. A bad cart has slop, so the first
## part of every turn does nothing, answers late, and pulls to one side and then the other.
## None of it is a dice roll: you can feel it coming and steer against it.

## Each is [on the loosest cart, on the steadiest one].
## The share of the way from the middle to full lock that does nothing.
const SLOP := [0.5, 0.0]
## How quickly the wheels follow the hands. Higher is quicker.
const RESPONSE := [1.8, 4.5]
## How hard the cart pulls aside at speed, as a share of full steering.
const PULL := [0.33, 0.15]
## Speed in m/s where the pull is at its worst.
const FULL_PULL := 18.0
## How quickly the driver turns the steering wheel, in full turns per second.
const HANDS := 4.0

## What the wheels do because of the driver, from -1 to 1.
var angle := 0.0
## What they do by themselves.
var drift := 0.0

var _cart: Cart
## Where the hands have the steering wheel, and where the slop leaves the post under it.
var _hands := 0.0
var _post := 0.0
var _clock: float


func _init(cart: Cart) -> void:
	_cart = cart
	_clock = cart.luck.randf() * 100.0


func update(delta: float) -> void:
	var wheel := _find_wheel()
	var steadiness := Handling.of(wheel, _wheels()).steadiness
	var slop := _pick(SLOP, steadiness)
	_hands = move_toward(_hands, _cart.steer, HANDS * delta)
	# The post only moves once the hands have taken up the slop on that side.
	_post = clampf(_post, _hands - slop, _hands + slop)
	var control := minf(wheel.steering * _cart.driver_skill, 1.0) if wheel and _cart.has_driver() else 0.0
	var wanted := _post / (1.0 - slop) * control
	var follow := 1.0 - exp(-delta * _pick(RESPONSE, steadiness))
	angle = lerpf(angle, wanted, follow)
	drift = lerpf(drift, _pull(delta) * _pick(PULL, steadiness), follow)


## Swings slowly from side to side, never quite the same way twice.
func _pull(delta: float) -> float:
	_clock += delta
	var way := sin(_clock * 1.7) * 0.6 + sin(_clock * 3.9 + 1.0) * 0.4
	return way * clampf(_cart.linear_velocity.length() / FULL_PULL, 0.0, 1.0)


## Null once the steering wheel has broken off. Then there is nothing left to steer with.
func _find_wheel() -> PartDef:
	for p in _cart.parts:
		if p.attached and p.def.is_steering():
			return p.def
	return null


func _wheels() -> Array:
	var found := []
	for p in _cart.parts:
		if p.attached and p.is_wheel():
			found.append([p.def, CartWheels.share_of_steering(_cart.center_of_mass.z, p.at.z)])
	return found


## The first upgrades help the most.
func _pick(ends: Array, steadiness: float) -> float:
	return lerpf(ends[1], ends[0], pow(1.0 - steadiness, 2.0))
