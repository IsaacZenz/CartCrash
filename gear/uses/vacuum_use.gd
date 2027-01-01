extends GearUse
## Vacuum cleaner: small loose things in front of you go into the tank by themselves. It takes both
## hands, so with one arm it is dead weight. While you carry something big it is on your back.

const REACH := 3.6
const SPEED := 7.0
## How far in front of you something has to be: 1 is straight ahead and 0 is beside you.
const AHEAD := 0.45


func update(_delta: float) -> void:
	var is_free := Limbs.arms(_me.walker.missing) == 2 and not _me.carrying.has_big()
	_me.carrying.tank = _def.holds if is_free else 0
	if _me.carrying.tank:
		Pull.draw(_me, _scavenge.loot, REACH, SPEED, _is_ahead)


func words() -> String:
	if _me.carrying.has_big():
		return ""
	if _me.carrying.tank == 0:
		return "The vacuum cleaner takes two hands"
	if _me.carrying.is_full():
		return "The tank is full. Empty it at your bin"
	return "Point the vacuum cleaner at loose scrap: %d of %d" % [_me.carrying.loot.size(), _me.carrying.tank]


func _is_ahead(loot: Loot) -> bool:
	var to := loot.at() - _me.walker.global_position
	to.y = 0.0
	return to.length() < Pull.CLOSE or to.normalized().dot(_me.walker.facing()) > AHEAD
