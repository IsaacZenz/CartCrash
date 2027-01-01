extends GearLook
## A can of air with a big red trumpet, clipped to the belt.

const CAN := Color("e9ecef")
const RED := Color("d8322c")


static func show() -> Node3D:
	var root := _horn()
	root.scale = Vector3.ONE * 1.3
	return root


static func wear(model: PersonModel) -> void:
	var horn := _horn()
	horn.position = Vector3(0.2, 0.0, -0.04)
	horn.rotation.z = -0.12
	put(model, "hips", horn)


## Stands on the ground, and the trumpet points to -Z.
static func _horn() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(0.042, 0.14, CAN, Vector3(0, 0.07, 0), -1.0, "metal"))
	root.add_child(Meshes.cylinder(0.043, 0.045, Color("2f6f8f"), Vector3(0, 0.07, 0), -1.0, "paint"))
	root.add_child(Meshes.cylinder(0.04, 0.03, CAN, Vector3(0, 0.155, 0), 0.016, "metal"))
	root.add_child(Meshes.box(Vector3(0.036, 0.04, 0.07), RED, Vector3(0, 0.185, 0), "paint", 0.01))
	root.add_child(bar(Vector3(0, 0.19, -0.02), Vector3(0, 0.2, -0.17), 0.014, RED, "paint", 0.05))
	root.add_child(bar(Vector3(0, 0.2, -0.165), Vector3(0, 0.201, -0.18), 0.056, RED.darkened(0.25), "paint"))
	return root
