class_name CrossbowLook
extends GearLook
## A small crossbow strapped to the lower arm. It is homemade: the bow is a bent leaf spring.

const WOOD := Color("8a5a33")
const STEEL := Color("7d858c")
const STRING := Color("efe6d2")
const FEATHER := Color("d8322c")


static func show() -> Node3D:
	var root := _bow()
	root.position.y = 0.05
	root.scale = Vector3.ONE * 1.4
	var holder := Node3D.new()
	holder.add_child(root)
	return holder


static func wear(model: PersonModel) -> void:
	var bow := _bow()
	bow.position = Vector3(0, 0.07, -0.16)
	put(model, "hand_r", bow)


## Its middle is in the middle of the root, and it points to -Z.
static func make_bolt(length: float) -> Node3D:
	var root := Node3D.new()
	root.add_child(bar(Vector3(0, 0, length / 2.0), Vector3(0, 0, -length * 0.4), 0.009, WOOD, "wood"))
	root.add_child(bar(Vector3(0, 0, -length * 0.4), Vector3(0, 0, -length / 2.0), 0.022, STEEL, "metal", 0.001))
	for turn: float in [0.0, PI / 2.0]:
		var feather := Meshes.box(Vector3(0.07, 0.003, 0.09), FEATHER, Vector3(0, 0, length * 0.38), "plain", 0.001)
		feather.rotation.z = turn
		root.add_child(feather)
	return root


## GearEvents hides "Loaded" while the bolt is gone.
static func _bow() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(Vector3(0.045, 0.04, 0.36), WOOD, Vector3.ZERO, "wood", 0.01))
	for z: float in [0.02, 0.11]:
		root.add_child(Meshes.box(Vector3(0.11, 0.05, 0.025), Color("3a2a1e"), Vector3(0, -0.03, z), "fabric", 0.01))
	for side: float in [-1.0, 1.0]:
		var bend := Vector3(side * 0.13, 0.01, -0.13)
		var tip := Vector3(side * 0.22, 0.01, -0.05)
		root.add_child(bar(Vector3(0, 0.01, -0.17), bend, 0.014, STEEL, "metal", 0.011))
		root.add_child(bar(bend, tip, 0.011, STEEL, "metal", 0.007))
		root.add_child(bar(tip, Vector3(0, 0.03, 0.06), 0.003, STRING))
	var bolt := make_bolt(0.32)
	bolt.name = "Loaded"
	bolt.position = Vector3(0, 0.032, -0.07)
	root.add_child(bolt)
	return root
