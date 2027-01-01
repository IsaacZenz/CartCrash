class_name HeldWeapon
extends RefCounted
## Shows a person's weapon: in their hand while it is free or swinging, and otherwise on their back.

## Where the grip is on each piece it can hang from, and how the weapon is turned there.
const IN_HAND := Vector3(0, -0.01, -0.33)
const HAND_LEAN := -0.85
const ON_BACK := Vector3(0.12, 0.06, 0.17)
const BACK_LEAN := 2.5

## One copy in each place it can be, of which one shows.
var _copies := {}


func _init(model: PersonModel, weapon: Weapon) -> void:
	for piece: String in ["hand_r", "hand_l", "chest"]:
		var copy: Node3D = weapon.look.build()
		copy.position = ON_BACK if piece == "chest" else IN_HAND
		copy.rotation = Vector3(0, PI / 2.0, 0) if piece == "chest" else Vector3(HAND_LEAN, 0, 0)
		if piece == "chest":
			copy.rotate(Vector3.BACK, BACK_LEAN)
		_copies[piece] = model.attach(piece, copy)
	show_on("hand_r")


## `piece` is "hand_r", "hand_l" or "chest", which means on the back.
func show_on(piece: String) -> void:
	for each: String in _copies:
		_copies[each].visible = each == piece


func remove() -> void:
	for holder: Node3D in _copies.values():
		holder.queue_free()


## Where it goes for someone who holds things like this.
static func place_for(missing: Array[String], hold: WalkPose.Hold, is_swinging: bool) -> String:
	var hands := Limbs.grips(missing)
	if hands[0] == "head" or Limbs.legs(missing) == 0:
		return "chest"
	return hands[0] if is_swinging or hold == WalkPose.Hold.NOTHING else "chest"
