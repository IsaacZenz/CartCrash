class_name Cart
extends RigidBody3D
## A whole cart is one physics body plus a list of what is attached to what.
## Parts only become their own bodies when their join snaps.
##
## This file holds the cart together. The work is done by CartWheels (rolling),
## CartDamage (what a hit does), CartBreakage (parts coming off), CartRiders
## (people coming off), CartTriggers (what the control panel fires), CartBoosters (pushing),
## CartScoops (throwing up the other cart), CartArms (wooden arms that swing down), CartSaws
## (being cut), CartHubs (what turns with a wheel), CartSwivel (turning platforms),
## CartKnocks (being hit by one), CartLean (your friends' weight), CartDig (scraping the
## ground) and CartBalance (weight).

signal crashed(at: Vector3, strength: float)
signal part_broke(at: Vector3, color: Color)
signal rider_lost(cart: Cart, is_little_guy: bool, ragdoll: Ragdoll)
## `limb` is a name from Limbs.
signal limb_lost(at: Vector3, limb: String)
## An arm came off someone still seated.
signal arm_torn(arm: LooseArm)
signal chunk_lost(chunk: Debris)
## A fragile part is gone, and left nothing behind.
signal shattered(index: int)
## Someone pressed this trigger's key. It counts from 1.
signal fired(number: int, part: CartPart)
## Its own swivel platform swung into it.
signal bumped(at: Vector3, strength: float)
## Something sharp on the other cart keeps cutting into this one here.
signal sawed(at: Vector3)

## Slower than this (m/s) counts as standing still.
const PARKED_SPEED := 0.4

var parts: Array[CartPart] = []
## -1 is full left, 1 is full right.
var steer := 0.0
var braking := false
## How much more this driver gets out of a steering wheel than you do. Never beyond full control.
var driver_skill := 1.0
## Which way each friend leans, or swings the platform they sit on, by seat. -1 is left, 1 is right.
var leans := {}
## Arms the driver has lost while still seated, by name. See Limbs.
var arms_off: Array[String] = []
## Speed change from the hardest single hit, for tuning.
var hardest_hit := 0.0

## Standing still after a crash. Nothing wears it down any more.
var is_parked := false

## Of the run it is in, or the one that waits while you build.
var context: RunContext
## The dice of the run it is in.
var luck: Luck

var joins := CartJoins.new(self)
var riders := CartRiders.new(self)
var breakage := CartBreakage.new(self)
var boosters := CartBoosters.new(self)
var scoops := CartScoops.new(self)
var arms := CartArms.new(self)
var damage := CartDamage.new(self)
## These are set once the parts are there.
var triggers: CartTriggers
var swivel: CartSwivel
var _wheels: CartWheels
var _lean := CartLean.new(self)
var _saws := CartSaws.new(self)
var _knocks := CartKnocks.new(self)


func _init(plan: Array[PlannedPart], team: String, trim: Color, of: RunContext, dice := Luck.new()) -> void:
	context = of
	luck = dice
	collision_layer = Layers.CARTS
	collision_mask = Layers.GROUND | Layers.CARTS | Layers.DEBRIS | Layers.PEOPLE
	contact_monitor = true
	# More than a crash ever has. When they don't all fit, which ones are left out is down to chance.
	max_contacts_reported = 256
	# Continuous collision is off on purpose: it reports only one contact per step,
	# which gives one cart the better end of a hit.
	can_sleep = false
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = 0.35
	physics_material_override.bounce = 0.1
	for planned in plan:
		var part := CartPart.new(planned, team, trim, context.crew)
		part.luck = luck
		part.toughness = CartBase.def_of(plan).toughness
		if part.is_rider() and plan[planned.parent].def().is_seat:
			part.sit_on(plan[planned.parent].def())
		add_child(part.shape)
		add_child(part.visual)
		parts.append(part)
	triggers = CartTriggers.new(self)
	swivel = CartSwivel.new(self)
	_wheels = CartWheels.new(self)
	CartBalance.update(self)


func launch(speed: float) -> void:
	linear_velocity = -global_basis.z * speed
	damage.expect(linear_velocity)


## Brakes until it stands still, and then holds it there.
func park() -> void:
	is_parked = true
	braking = true


func lean_of(seat: String) -> float:
	return leans.get(seat, 0.0)


func lean_all(way: float) -> void:
	for seat in Crew.SEATS:
		leans[seat] = way


func has_little_guy() -> bool:
	return parts.any(func(p: CartPart) -> bool: return p.attached and p.is_little_guy())


func has_driver() -> bool:
	return parts.any(func(p: CartPart) -> bool: return p.attached and p.type == "driver")


func attached_count() -> int:
	return parts.reduce(func(n: int, p: CartPart) -> int: return n + int(p.attached), 0)


## How much of the cart is still on it and in good shape, from 0 to 1.
func condition() -> float:
	var left := 0.0
	for p in parts:
		left += p.health if p.attached else 0.0
	return left / parts.size()


func _physics_process(delta: float) -> void:
	if not is_parked:
		swivel.turn(delta)
	_wheels.roll(delta)
	CartHubs.turn(self)
	_lean.shift(delta)
	if is_parked:
		_come_to_rest()
	else:
		boosters.burn(delta)
		boosters.push()
		scoops.swing(delta)
		scoops.push()
		arms.swing(delta)
		riders.spill_if_flipped(delta)


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var order := CartContacts.in_order(state)
	if not is_parked:
		damage.check(state, order)
		_saws.feel(state, order)
		_knocks.feel(state, order)
	CartDig.scrape(self, state, order)


func _come_to_rest() -> void:
	if linear_velocity.length() < PARKED_SPEED and angular_velocity.length() < PARKED_SPEED:
		freeze = true
		set_physics_process(false)
