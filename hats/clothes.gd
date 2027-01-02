class_name Clothes
extends Node
## The vanity items on one PersonModel. When that person changes clothes at the mirror, everyone
## who looks like them changes too.

## They put something else on.
signal changed

var _model: PersonModel
var _person: String
var _worn := {}
var _holders := {}


## `outfit` is for a replay, where people keep on what they wore then. Without it they wear what they wear now.
func _init(model: PersonModel, person: String, outfit: Variant = null) -> void:
	_model = model
	_person = person
	if outfit == null:
		add_to_group(group_of(person))
	wear(Outfits.of(person) if outfit == null else outfit)


## Every Clothes of the same person is in this group.
static func group_of(person: String) -> String:
	return "clothes_of_" + person


func wear(outfit: Dictionary) -> void:
	for slot: Vanity.Slot in Vanity.SLOT_NAMES:
		var item: String = outfit.get(slot, "")
		if item == _worn.get(slot, ""):
			continue
		if _holders.has(slot):
			_holders[slot].queue_free()
			_holders.erase(slot)
		_worn[slot] = item
		if item:
			var place := Node3D.new()
			place.transform = Fit.place(slot, _person)
			place.add_child(Vanity.build(item))
			_holders[slot] = _model.attach(Fit.piece(slot), place)
	changed.emit()
