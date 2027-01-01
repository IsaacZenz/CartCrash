extends Object
## A yellow hard hat.

const YELLOW := Color("f5c518")


static func dress(model: PersonModel, _number: int) -> void:
	var hat := Node3D.new()
	hat.position = Vector3(0, 0.15, -0.03)
	hat.scale = Vector3.ONE * 1.14
	hat.rotation.x = -0.1
	var shell := Dome.make(0.125, YELLOW, "ceramic")
	shell.scale = Vector3(1, 0.95, 1.1)
	hat.add_child(shell)
	hat.add_child(Meshes.cylinder(0.142, 0.014, YELLOW, Vector3(0, 0.0, 0), 0.136, "ceramic"))
	hat.add_child(Meshes.box(Vector3(0.18, 0.012, 0.08), YELLOW, Vector3(0, 0, -0.14), "ceramic", 0.006))
	for x: float in [-0.04, 0.0, 0.04]:
		var at := Vector3(x, 0.118 - absf(x) * 0.15, 0)
		hat.add_child(Meshes.box(Vector3(0.016, 0.03, 0.11), YELLOW.darkened(0.08), at, "ceramic", 0.008))
	model.put_on_hat(hat)
