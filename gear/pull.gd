class_name Pull
## Draws loose things towards someone's hands. For the vacuum cleaner and the magnet glove.

## Close enough to grab, in metres.
const CLOSE := 0.75


## Moves everything within reach that `suits` agrees with, and picks up what arrives, as long as there
## is room for it.
static func draw(me: Scavenger, list: LootList, reach: float, speed: float, suits: Callable) -> void:
	if me.carrying.is_full():
		return
	var to := me.walker.middle()
	for loot in list.all:
		if loot.kind != Loot.Kind.SMALL or not loot.is_free():
			continue
		var gap := to - loot.at()
		if gap.length() > reach or not suits.call(loot):
			continue
		if gap.length() > CLOSE:
			loot.bodies[0].linear_velocity = gap.normalized() * speed
		elif not me.carrying.is_full():
			me.carrying.pick_up(loot)
