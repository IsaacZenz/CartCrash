class_name CartPart
## One part on a cart: where it is, how worn it is, and what it looks like.

## How fast parts wear when pushed past what they can hold. Higher breaks more per crash.
const WEAR := 0.8
## The same for how riders lose their grip.
const RIDER_WEAR := 1.4
## One hit can't take more than this off a part, so no part shatters on first contact.
const MOST_WEAR := 0.6
## Parts start to wear at this share of their strength.
const WEAR_FROM := 0.6
const MOST_KNOCK := 0.16
## How far the door of a cage swings out, in radians.
const DOOR_OPEN := 2.0
const DIRT := Color("4a3c30")

var type: String
var def: PartDef
var parent: int
## Where it is now, measured from the middle of the deck.
var at: Vector3
var tilt: Vector3
## The same while its swivel platform faces the way it was built. Only differs on a platform.
var rest_at: Vector3
var rest_tilt: Vector3
var color: Color
var team: String
var hold: float
var strength: float
## 1 is new, 0 falls off.
var health: float
## Divides the wear. It comes from the cart's base, and does nothing for people.
var toughness := 1.0
## What a rider sits on, or null.
var seat: PartDef
var attached := true
## The dice of the run its cart is in. Only needed to wear it down.
var luck: Luck
## A chicken got out of it.
var is_open := false
var shape := CollisionShape3D.new()
var visual: Node3D
## How far a wheel has turned.
var spin := 0.0
## How far a wheel hangs from where it was mounted, because of its spring.
var sag := Vector3.ZERO
## How far its swivel platform has turned it.
var _swing := Transform3D.IDENTITY


func _init(planned: PlannedPart, team_name: String, trim: Color, crew: Crew) -> void:
	type = planned.type
	def = PartLibrary.find(type)
	parent = planned.parent
	rest_at = planned.at
	at = rest_at
	team = team_name
	rest_tilt = planned.tilt
	tilt = rest_tilt
	health = planned.health
	hold = planned.hold
	strength = def.strength * hold
	color = trim if def.uses_trim_color else def.color
	_make_shape()
	_make_visual(crew)


func is_wheel() -> bool:
	return def.role == PartDef.Role.WHEEL


func is_rider() -> bool:
	return def.role == PartDef.Role.RIDER


func is_little_guy() -> bool:
	return type == "little_guy"


func rest() -> Transform3D:
	return Transform3D(Basis.from_euler(rest_tilt), rest_at)


## Turns it along with its platform.
func swing_to(swing: Transform3D) -> void:
	_swing = swing
	at = swing * rest_at
	_face()
	shape.transform = Transform3D(Basis.from_euler(tilt), at)


## Tells a rider what they sit on. A belt shows on them, so it is gone once they are thrown out.
func sit_on(new_seat: PartDef) -> void:
	seat = new_seat
	if seat.has_belt:
		visual.add_child(SeatBelt.new(def.body_scale))


## Wears the part down by how far the push goes past what it can hold. True once it gives out.
## This and cut() are only for CartDamage. To hurt a part, make a Blow.
func wear(load: float) -> bool:
	# The seat takes the jolt out of what someone feels. If it made them stronger instead, they
	# would pass a harder hit on to the cart.
	var felt := load / seat.keeps_in if seat else load
	if def.is_fragile:
		# It never wears a little, so this is the only way a better base can help.
		felt /= toughness
	var over := felt / strength - WEAR_FROM
	if over <= 0.0:
		return false
	if def.is_fragile:
		health = 0.0
		return true
	# People have nothing to crumple, so a big enough jolt throws them straight off.
	health -= over * RIDER_WEAR if is_rider() else minf(over * WEAR, MOST_WEAR) / toughness
	if def.role == PartDef.Role.STRUCTURE and not def.stays_straight:
		rest_tilt += luck.any_way(minf(over, 1.0) * MOST_KNOCK)
		_face()
	_show_wear()
	return health <= 0.0


## Wears the part down by something that keeps cutting. True once it gives out.
func cut(amount: float) -> bool:
	health -= amount / strength / toughness
	_show_wear()
	return health <= 0.0


## Sets the damage straight, when another computer worked it out. `new_tilt` is a rest_tilt.
func match_wear(new_health: float, new_tilt: Vector3) -> void:
	health = new_health
	if not is_wheel():
		rest_tilt = new_tilt
		_face()
	_show_wear()


## Takes the part off the cart. Whatever it turns into is made elsewhere.
func detach() -> void:
	attached = false
	shape.disabled = true
	visual.visible = false


func make_look() -> Node3D:
	var look: Node3D = def.look.build(def.size, color, def.finish)
	if is_open:
		_swing_open(look)
	return look


## Lets the chicken out of a cage.
func open() -> void:
	is_open = true
	_swing_open(visual)


func _make_shape() -> void:
	var box := BoxShape3D.new()
	# A wheel's solid shape is smaller than it looks, because its spring does the rolling.
	box.size = def.size * (0.6 if is_wheel() else 1.0)
	shape.shape = box
	shape.position = at
	shape.rotation = tilt


func _make_visual(crew: Crew) -> void:
	visual = crew.person(team, def, is_little_guy()) if is_rider() else make_look()
	if is_rider():
		visual.sit()
	visual.position = at
	visual.rotation = tilt
	_show_wear()


func _swing_open(look: Node3D) -> void:
	look.get_node("Bird").visible = false
	look.get_node("Door").rotation.y = DOOR_OPEN


func _face() -> void:
	tilt = rest_tilt
	if _swing != Transform3D.IDENTITY:
		tilt = (_swing.basis * Basis.from_euler(rest_tilt)).get_euler()
	if not is_wheel():
		visual.position = at
		visual.rotation = tilt


## Battered parts get darker and dirtier.
func _show_wear() -> void:
	if is_rider() or health > 0.98:
		return
	for mesh: MeshInstance3D in visual.find_children("*", "MeshInstance3D", true, false):
		var paint: StandardMaterial3D = mesh.material_override
		if not paint.has_meta("clean"):
			paint.set_meta("clean", paint.albedo_color)
		paint.albedo_color = paint.get_meta("clean").lerp(DIRT, (1.0 - maxf(health, 0.0)) * 0.6)
