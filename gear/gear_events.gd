class_name GearEvents
## Changes how someone's gear looks when it does something. The same on every computer. The sounds
## are in effects/gear_effects.gd.


## Gives a new walker what is in their slot. Returns their crossbow bolt, or null.
static func equip(walker: Walker, crowd: Crowd) -> Bolt:
	walker.gear = crowd.context.crew.gear_of(walker.team, walker.type)
	if not walker.gear:
		return null
	if GearLibrary.find(walker.gear).weapon:
		walker.arm(GearLibrary.find(walker.gear).weapon)
	if walker.gear != "crossbow":
		return null
	var bolt := Bolt.new(crowd.context.ground)
	crowd.add_child(bolt)
	return bolt


static func show(walker: Walker, bolt: Bolt, what: String, crew: Crew) -> void:
	match what:
		"break":
			# So the floppy body they turn into later has none either.
			crew.gear[walker.team].erase(walker.type)
			GearLook.undress(walker.body.model)
		"shoot":
			walker.body.swing(false)
			bolt.visible = true
			_show_loaded(walker, false)
		"fetch":
			bolt.visible = false
			_show_loaded(walker, true)


## `things` is what Crowd.loads has for them.
static func carry(walker: Walker, things: Array) -> void:
	if walker.gear == "vacuum":
		VacuumLook.stow(walker.body.model, not things.is_empty() and things[0][2])


static func _show_loaded(walker: Walker, is_loaded: bool) -> void:
	var loaded: Node3D = walker.body.model.find_child("Loaded", true, false)
	if loaded:
		loaded.visible = is_loaded
