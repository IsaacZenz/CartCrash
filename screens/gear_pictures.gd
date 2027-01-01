class_name GearPictures
extends PartPictures
## Takes the pictures for the gear shop.


func _build(gear: String) -> Node3D:
	return GearLook.model_of(gear)


## Nothing else to go by than the model itself.
func _box_of(_gear: String) -> AABB:
	return AABB(Vector3(-0.05, 0.1, -0.05), Vector3.ONE * 0.1)
