extends GearLook
## Goalie pads: leg pads as big as doors, a chest protector and shoulder caps.

const WHITE := Color("f1efe6")
const RED := Color("b8382e")
const BLACK := Color("2a2a2c")


static func show() -> Node3D:
	var root := Node3D.new()
	for side: float in [-1.0, 1.0]:
		var pad := _leg_pad()
		pad.position = Vector3(side * 0.13, 0.26, 0.0)
		root.add_child(pad)
	var chest := _chest_pad()
	chest.position = Vector3(0, 0.45, 0.16)
	root.add_child(chest)
	return root


static func wear(model: PersonModel) -> void:
	for foot: String in ["foot_l", "foot_r"]:
		var pad := _leg_pad()
		pad.position = Vector3(0, -0.2, -0.065)
		put(model, foot, pad)
	put(model, "chest", _chest_pad())
	for arm: String in ["arm_l", "arm_r"]:
		var side := 1.0 if arm == "arm_r" else -1.0
		var cap := Node3D.new()
		cap.add_child(blob(Vector3(0.19, 0.17, 0.2), WHITE, Vector3(side * 0.02, -0.01, 0), "ceramic"))
		cap.add_child(Meshes.box(Vector3(0.13, 0.13, 0.14), RED, Vector3(side * 0.02, -0.15, 0), "fabric", 0.04))
		put(model, arm, cap)


static func _leg_pad() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(Vector3(0.19, 0.5, 0.07), WHITE, Vector3.ZERO, "fabric", 0.03))
	root.add_child(Meshes.box(Vector3(0.21, 0.13, 0.1), RED, Vector3(0, 0.1, -0.01), "fabric", 0.04))
	for x: float in [-0.055, 0.0, 0.055]:
		root.add_child(Meshes.box(Vector3(0.012, 0.44, 0.02), RED, Vector3(x, -0.02, -0.032), "fabric", 0.005))
	for y: float in [-0.12, 0.02]:
		root.add_child(Meshes.box(Vector3(0.16, 0.025, 0.12), BLACK, Vector3(0, y, 0.06), "rubber", 0.01))
	return root


## Measured from the waist, like the chest bone.
static func _chest_pad() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.box(Vector3(0.36, 0.3, 0.09), WHITE, Vector3(0, 0.25, -0.145), "fabric", 0.04))
	root.add_child(Meshes.box(Vector3(0.3, 0.11, 0.1), RED, Vector3(0, 0.07, -0.135), "fabric", 0.04))
	for side: float in [-1.0, 1.0]:
		root.add_child(Meshes.box(Vector3(0.15, 0.13, 0.04), RED, Vector3(side * 0.085, 0.29, -0.18), "fabric", 0.02))
		root.add_child(bar(Vector3(side * 0.12, 0.38, -0.16), Vector3(side * 0.12, 0.41, 0.06), 0.022, BLACK, "rubber"))
	return root
