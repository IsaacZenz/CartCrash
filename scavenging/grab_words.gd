class_name GrabWords
## Says what your hands, or whatever you have left, can do right now.


static func describe(person: Scavenger) -> String:
	var missing := person.walker.missing
	if person.walker.is_down:
		return "You're seeing birds..."
	var lines: Array[String] = []
	if person.gear.words():
		lines.append(person.gear.words())
	var wanted := person.carrying.target()
	if wanted:
		var spills := ", and spill the tank" if person.carrying.tank and person.carrying.loot else ""
		lines.append("Right click: " + _picking_up(wanted, missing) + spills)
	elif person.carrying.tank:
		pass
	elif person.carrying.loot.size() > 1:
		lines.append("Take them to your bin     Right click: put one down")
	elif person.carrying.loot:
		lines.append("Take it to your bin     Right click: put it down")
	lines.append("Left click: " + _using(person.carrying.ready_one(), missing, person.walker.weapon))
	return "\n".join(lines)


static func _picking_up(wanted: Loot, missing: Array[String]) -> String:
	if wanted.kind == Loot.Kind.BIG:
		if Limbs.arms(missing) == 0:
			return "drag the %s with your teeth" % wanted.title
		return "%s the %s" % ["drag" if Limbs.legs(missing) == 0 else "heave up", wanted.title]
	var how := " with your teeth" if Limbs.arms(missing) == 0 else ""
	return "pick up the %s%s" % [wanted.title, how]


static func _using(held: Loot, missing: Array[String], weapon: String) -> String:
	if held and held.kind == Loot.Kind.LIMB:
		return "throw the " + held.title
	if weapon and Limbs.arms(missing) > 0:
		return "swing your " + Weapon.find(weapon).title
	if held and held.kind == Loot.Kind.SMALL and Limbs.arms(missing) > 0:
		return "swing the " + held.title
	return "headbutt" if Limbs.arms(missing) == 0 else "punch"
