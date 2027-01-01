extends Object
## A space soldier on a budget: a bucket for a helmet, with a wide visor and an antenna, and cream
## and teal armour that looks like kitchen things. It should look like nobody else's soldier.

const SHELL := Color("e8e2d0")
const TEAL := Color("1f8f8a")
const VISOR := Color("35123f")
const LIGHT := Color("ff4fd8")


static func dress(model: PersonModel, _number: int) -> void:
	model.put_on_hat(_helmet())
	var chest := Node3D.new()
	chest.add_child(Meshes.box(Vector3(0.36, 0.27, 0.09), SHELL, Vector3(0, 0.13, -0.15), "ceramic", 0.025))
	chest.add_child(Meshes.box(Vector3(0.34, 0.27, 0.05), SHELL, Vector3(0, 0.13, 0.11), "ceramic", 0.025))
	chest.add_child(Meshes.box(Vector3(0.15, 0.08, 0.03), TEAL, Vector3(0, 0.12, -0.182), "paint", 0.01))
	for x: float in [-0.045, 0.0, 0.045]:
		chest.add_child(Meshes.ball(0.013, LIGHT, Vector3(x, 0.12, -0.2), "ceramic"))
	model.attach("chest", chest)
	for side: String in ["l", "r"]:
		var shoulder := Meshes.ball(0.085, TEAL, Vector3(0, -0.01, 0), "paint")
		model.attach("arm_" + side, shoulder)
		model.attach("hand_" + side, _sleeve(0.055, 0.17, Vector3(0, 0, -0.12), SHELL))
		model.attach("leg_" + side, _sleeve(0.095, 0.2, Vector3(0, 0, -0.2), SHELL))
		var knee := Meshes.ball(0.066, TEAL, Vector3(0, 0, -0.03), "paint")
		model.attach("foot_" + side, knee)
		var shin := Meshes.cylinder(0.088, 0.24, SHELL, Vector3(0, -0.22, 0.01), 0.092, "ceramic")
		model.attach("foot_" + side, shin)


static func _helmet() -> Node3D:
	var hat := Node3D.new()
	hat.position = Vector3(0, 0.09, -0.02)
	hat.add_child(Meshes.cylinder(0.158, 0.27, SHELL, Vector3(0, 0.03, 0), 0.125, "ceramic"))
	hat.add_child(Meshes.cylinder(0.125, 0.03, SHELL, Vector3(0, 0.18, 0), 0.09, "ceramic"))
	hat.add_child(Meshes.cylinder(0.164, 0.025, TEAL, Vector3(0, -0.1, 0), -1.0, "paint"))
	hat.add_child(Meshes.box(Vector3(0.25, 0.075, 0.09), TEAL, Vector3(0, 0.045, -0.115), "paint", 0.03))
	hat.add_child(Meshes.box(Vector3(0.225, 0.05, 0.09), VISOR, Vector3(0, 0.045, -0.122), "ceramic", 0.022))
	hat.add_child(Meshes.cylinder(0.005, 0.14, TEAL, Vector3(0.09, 0.24, 0.02), -1.0, "metal"))
	hat.add_child(Meshes.ball(0.018, LIGHT, Vector3(0.09, 0.32, 0.02), "ceramic"))
	return hat


## Around a piece that points forward.
static func _sleeve(radius: float, length: float, at: Vector3, color: Color) -> Node3D:
	var sleeve := Meshes.cylinder(radius, length, color, at, radius * 1.1, "ceramic")
	sleeve.rotation.x = PI / 2.0
	return sleeve
