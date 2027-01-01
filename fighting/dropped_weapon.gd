class_name DroppedWeapon
extends LooseScrap
## A weapon that someone lost, lying around for whoever wants it. It is no scrap, so a bin doesn't
## take it.

const LEAN := -0.85

## Its name in fighting/weapons.
var weapon: String
## From the grip to the middle of it.
var _middle: Vector3


func _init(what: String) -> void:
	weapon = what
	var model: Node3D = Weapon.find(what).look.build()
	var around := _bounds(model)
	_middle = around.get_center()
	model.position = -_middle
	super({model = model, size = around.size, title = Weapon.find(what).title, material = ""}, 0)
	worth = {}


## Where it goes, from the hand, so that the hand is around the grip.
func in_hand() -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, LEAN), Vector3.ZERO).translated_local(_middle)


static func _bounds(model: Node3D) -> AABB:
	var around := AABB()
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var place := mesh.transform
		var above := mesh.get_parent()
		while above != model:
			place = above.transform * place
			above = above.get_parent()
		around = around.merge(place * mesh.get_aabb())
	return around
