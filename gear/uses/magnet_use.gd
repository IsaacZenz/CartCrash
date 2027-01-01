extends GearUse
## Magnet glove: loose metal flies to you from all around. It needs a hand to be on.

const REACH := 5.5
const SPEED := 6.0
## Seconds it leaves things alone after you put something down.
const REST := 2.0

var _grabs_seen := 0
var _rest := 0.0


func _init(me: Scavenger, scavenge: Scavenge, def: GearDef) -> void:
	super(me, scavenge, def)
	_grabs_seen = me.walker.input.grabs


func update(delta: float) -> void:
	_rest -= delta
	if _me.walker.input.grabs != _grabs_seen:
		_grabs_seen = _me.walker.input.grabs
		_rest = REST
	if _rest <= 0.0 and Limbs.arms(_me.walker.missing) > 0:
		Pull.draw(_me, _scavenge.loot, REACH, SPEED, func(loot: Loot) -> bool: return loot.worth.has("metal"))
