class_name CartArms
## Wooden arms, which swing down by themselves when the cart crashes into the other one. The arm hits
## whatever is in its way, on either cart, and rests on what it can't get through. Each works once a ride.

## A softer touch than this (m/s) doesn't set it off.
const TOUCH := CrashRun.REAL_CRASH
## How quickly it picks up speed, in radians per second, every second. About a third of a second all the way.
const PULL := 40.0
## How much of its speed it keeps after breaking something.
const THROUGH := 0.6
## How hard the thump shakes everyone on the cart that it lands on, in kg*m/s.
const SHAKE := 160.0
## The share of that which someone under a roof feels.
const COVERED := 0.1
## The fastest it throws someone who was off already, in m/s.
const FLING := 14.0
## How finely a step is looked at, so the fist can't skip past anything.
const LOOKS := 4

## Off when another computer decides what breaks.
var decides := true

var _cart: Cart
var _arms: Array[CartPart] = []
var _angle := {}
var _rate := {}
## What is left of the blow of each.
var _power := {}
## What each already touched while it stood up. It was built that way, so it doesn't count.
var _beside := {}


func _init(cart: Cart) -> void:
	_cart = cart
	cart.crashed.connect(_on_crashed)


## Whether this one has been set off.
func is_used(part: CartPart) -> bool:
	return part in _arms


func angle_of(part: CartPart) -> float:
	return _angle.get(part, ArmPath.RAISED)


func _on_crashed(_at: Vector3, strength: float) -> void:
	if strength < TOUCH or _cart.is_parked:
		return
	for part in _cart.parts:
		if part.def.arm_length > 0.0 and part.attached and part not in _arms:
			_arms.append(part)
			_angle[part] = ArmPath.RAISED
			_rate[part] = 0.0
			_power[part] = part.def.arm_power


func swing(delta: float) -> void:
	for part in _arms:
		if not part.attached or _angle[part] >= ArmPath.DOWN:
			continue
		if part not in _beside:
			_beside[part] = _touching(part, ArmPath.RAISED).map(func(touch: Array) -> CartPart: return touch[2])
		_rate[part] += PULL * delta
		for i in LOOKS:
			if _angle[part] < ArmPath.DOWN:
				_move(part, delta / LOOKS)
		part.visual.get_node("Arm").rotation.x = -_angle[part]


func _move(part: CartPart, delta: float) -> void:
	var next := minf(_angle[part] + _rate[part] * delta, ArmPath.DOWN)
	var touches := _touching(part, next).filter(func(touch: Array) -> bool: return touch[2] not in _beside[part])
	if decides:
		_throw_people(part, next)
		for touch: Array in touches:
			_hit(part, touch[0], touch[1])
	# A friend's computer waits here until it hears whether that broke.
	if touches.any(func(touch: Array) -> bool: return touch[2].attached):
		_rate[part] = 0.0
		return
	if touches:
		_rate[part] *= THROUGH
	_angle[part] = next


func _hit(part: CartPart, struck: Cart, index: int) -> void:
	var power: float = _power[part]
	if power <= 0.0 or not struck.parts[index].attached:
		return
	var way := _way(part)
	var speed: float = _rate[part] * part.def.arm_length
	if power == part.def.arm_power:
		_shake(struck, speed)
	_power[part] = Smash.part(struck, index, power, way, speed, "arm")
	struck.bumped.emit(struck.to_global(struck.parts[index].at), speed)


## People who sit badly fall off when it lands on their cart, wherever that is. A roof keeps most of it off.
func _shake(struck: Cart, speed: float) -> void:
	for index in struck.parts.size():
		var person := struck.parts[index]
		if not person.is_rider() or not person.attached:
			continue
		var load := SHAKE * (COVERED if CartCover.is_covered(struck, person) else 1.0)
		var shake := Blow.new(struck, index, Blow.Kind.JOLT, "arm", load, speed / 2.0)
		shake.at_once = true
		CartDamage.apply(shake)


## Everyone who was thrown off a cart and is in the way, no matter whose.
func _throw_people(part: CartPart, angle: float) -> void:
	var fist := PartHits.place(_cart, part) * ArmPath.fist(part.def, angle)
	for body in Smash.people_near(_cart.get_world_3d(), fist, ArmPath.FIST):
		var speed := minf(_rate[part] * part.def.arm_length, FLING)
		body.linear_velocity = _cart.linear_velocity + _way(part) * speed


## Which way the fist is going.
func _way(part: CartPart) -> Vector3:
	var turned := Vector3(0, -sin(_angle[part]), -cos(_angle[part]))
	return PartHits.place(_cart, part).basis * turned


## Parts and people on either cart that the arm touches at this angle, as [cart, index, part]. The highest
## come first, because it comes from above.
func _touching(part: CartPart, angle: float) -> Array:
	var found := []
	var query := PhysicsShapeQueryParameters3D.new()
	query.collision_mask = Layers.CARTS
	for box: Array in ArmPath.boxes(part.def, angle):
		query.shape = BoxShape3D.new()
		query.shape.size = box[1] * 2.0
		query.transform = PartHits.place(_cart, part) * box[0]
		for hit in _cart.get_world_3d().direct_space_state.intersect_shape(query):
			var index: int = hit.collider.joins.part_of_shape(hit.shape)
			var struck: CartPart = hit.collider.parts[index]
			if struck != part and struck.attached and [hit.collider, index, struck] not in found:
				found.append([hit.collider, index, struck])
	found.sort_custom(func(a: Array, b: Array) -> bool:
		return a[0].to_global(a[2].at).y > b[0].to_global(b[2].at).y)
	return found
