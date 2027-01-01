extends GearUse
## Hockey pads: the first knockout of a run only makes you stumble, and leaves the pads in pieces.

var _is_whole := true


func softens_knockout() -> bool:
	if not _is_whole:
		return false
	_is_whole = false
	_scavenge.crowd.use_gear(_me.number, "break")
	return true


func words() -> String:
	return "Your pads will take one knockout" if _is_whole else "Your pads are in pieces"
