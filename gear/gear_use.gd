class_name GearUse
extends RefCounted
## What someone's gear does while they are on foot. Runs on the host. Each script in gear/uses
## starts from this one and changes what it needs. This one does nothing, for empty slots.

var _me: Scavenger
var _scavenge: Scavenge
var _def: GearDef
var _presses_seen := 0


func _init(me: Scavenger, scavenge: Scavenge, def: GearDef) -> void:
	_me = me
	_scavenge = scavenge
	_def = def
	# Presses keep counting between runs.
	_presses_seen = me.walker.input.gadgets


static func of(me: Scavenger, scavenge: Scavenge) -> GearUse:
	var gear := me.walker.gear
	var def := GearLibrary.find(gear) if gear else null
	var kind: Script = def.use if def and def.use else GearUse
	return kind.new(me, scavenge, def)


## Call this instead of update() while they are knocked out, so nothing goes off when they get up.
func lie_still() -> void:
	_presses_seen = _me.walker.input.gadgets


func update(_delta: float) -> void:
	pass


## A line about what it can do right now, or "".
func words() -> String:
	return ""


## True when it takes a knockout for them.
func softens_knockout() -> bool:
	return false


## True once for every press of the gear key.
func _is_pressed() -> bool:
	var is_new := _me.walker.input.gadgets != _presses_seen
	_presses_seen = _me.walker.input.gadgets
	return is_new
