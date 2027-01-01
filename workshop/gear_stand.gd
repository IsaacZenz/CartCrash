class_name GearStand
extends ShopStand
## The gear shop and the woman who runs it.

const STRIPED := [Color("2f6f8f"), Color("efe6d2")]
## Things on the counter: gear, place, turn.
const GEAR := [
	["air_horn", Vector3(-0.95, 1.02, 0), 0.4], ["running_shoes", Vector3(-0.45, 1.02, 0), 2.6],
	["crossbow", Vector3(0.75, 1.02, 0), 1.3],
]


func _init() -> void:
	super("GEAR SHOP", "gearkeeper", STRIPED)


func _add_wares() -> void:
	for ware: Array in GEAR:
		var model := GearLook.model_of(ware[0])
		model.position += ware[1]
		model.rotation.y += ware[2]
		add_child(model)
