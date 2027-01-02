class_name Spoils
extends Node3D
## What falls out of a rival's hands in a knockout: a pitchfork to take, or a briefcase that bursts
## open with cash. The host calls fall(), and a friend's computer calls it too through FootReplay.

signal fell(who: int, things: Array[LooseScrap])

const VIOLENCE := 6.0

## The dice of the run.
var luck: Luck


## Does nothing for someone whose weapon stays with them. Call it while they still stand.
func fall(who: int, walker: Walker, push: Vector3) -> void:
	var weapon := Weapon.find(walker.weapon) if walker.weapon else null
	if not weapon or not (weapon.can_be_taken or weapon.wads):
		return
	var hand: Transform3D = walker.global_transform * walker.body.places()[_hand_of(walker)]
	var things: Array[LooseScrap] = []
	if weapon.can_be_taken:
		things.append(DroppedWeapon.new(walker.weapon))
	for i in weapon.wads:
		things.append(LooseScrap.new(ScrapLooks.cash(), ScrapValue.CASH))
	for thing in things:
		add_child(thing)
		thing.fling(hand.origin, push, VIOLENCE, luck)
	if weapon.wads:
		var case := LostHat.new(weapon.look.build_open())
		add_child(case)
		case.fly_from(hand.origin)
	walker.arm("")
	fell.emit(who, things)


func _hand_of(walker: Walker) -> String:
	return "hand_l" if "arm_r" in walker.missing else "hand_r"
