extends Object
## Round glasses and a string of pearls.

const PEARL := Color("f3eee4")
const WIRE := Color("b08d3c")


static func dress(model: PersonModel, _number: int) -> void:
	for x: float in [-0.034, 0.034]:
		var glass := Meshes.ring(0.028, 0.006, WIRE, Vector3(x, 0.112, -0.125), "gold")
		glass.rotation.x = PI / 2.0
		model.add_to_head(glass)
	model.add_to_head(Meshes.box(Vector3(0.016, 0.005, 0.005), WIRE, Vector3(0, 0.114, -0.127), "gold", 0.001))
	for i in 11:
		var turn := lerpf(-1.25, 1.25, i / 10.0)
		var at := Vector3(sin(turn) * 0.085, -0.055 - 0.035 * cos(turn), -cos(turn) * 0.075 - 0.02)
		model.add_to_head(Meshes.ball(0.011, PEARL, at, "ceramic"))
