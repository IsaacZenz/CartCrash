class_name GearLook
extends PartLook
## Every model script in gear/looks starts from this one, and has its own wear(). The bones it hangs
## things on are the pieces of BodyPlan. Each piece starts where it is joined to the body: a hand
## at the elbow, reaching to -Z, and a foot at the knee, reaching down.


## The whole thing by itself, for the shop. Stands on the ground, facing -Z.
static func show() -> Node3D:
	return Node3D.new()


static func wear(_model: PersonModel) -> void:
	pass


## Hangs something on one piece of a person.
static func put(model: PersonModel, piece: String, thing: Node3D) -> void:
	model.add_to(piece, thing).set_meta("gear", true)


## Takes everything off again.
static func undress(model: PersonModel) -> void:
	for holder in model.find_children("*", "BoneAttachment3D", true, false):
		if holder.has_meta("gear"):
			holder.queue_free()


## Puts everyone's gear on them. Call it for each new model of a person.
static func dress(model: PersonModel, team: String, seat: String) -> void:
	var gear: String = Crew.gear.get(team, {}).get(seat, "")
	if not gear:
		return
	var def := GearLibrary.find(gear)
	if def.look:
		def.look.wear(model)
	if def.weapon:
		model.hold(def.weapon)
		model.show_weapon("chest")


## Anything the gear shop sells, by itself.
static func model_of(gear: String) -> Node3D:
	var def := GearLibrary.find(gear)
	return def.look.show() if def.look else _stand_weapon(Weapon.find(def.weapon))


## Leaning a little, with its grip at the bottom.
static func _stand_weapon(weapon: Weapon) -> Node3D:
	var root := Node3D.new()
	var model: Node3D = weapon.look.build()
	model.position.y = 0.1
	model.rotation = Vector3(0, PI / 2.0, -0.5)
	root.add_child(model)
	return root
