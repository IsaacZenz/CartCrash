extends Object
## A flat striped cap and a broken shackle around one ankle.

const WHITE := Color("e8e6de")
const BLACK := Color("26262a")
const IRON := Color("6d7276")


static func dress(model: PersonModel, number: int) -> void:
	var hat := Node3D.new()
	hat.position = Vector3(0, 0.185, -0.03)
	hat.scale = Vector3.ONE * 1.1
	hat.rotation.x = -0.12
	for i in 4:
		var color := WHITE if i % 2 else BLACK
		hat.add_child(Meshes.cylinder(0.113, 0.02, color, Vector3(0, 0.02 * i - 0.02, 0), -1.0, "fabric"))
	hat.add_child(Meshes.cylinder(0.106, 0.012, WHITE, Vector3(0, 0.054, 0), 0.09, "fabric"))
	model.put_on_hat(hat)
	model.add_to("foot_r" if number % 2 else "foot_l", _shackle())


static func _shackle() -> Node3D:
	var iron := Node3D.new()
	iron.position = Vector3(0, -0.36, 0.0)
	iron.add_child(Meshes.ring(0.075, 0.022, IRON, Vector3.ZERO, "metal"))
	for i in 3:
		var link := Meshes.ring(0.024, 0.009, IRON, Vector3(0, -0.015 - 0.02 * i, 0.085 + 0.008 * i), "metal")
		link.rotation = Vector3(PI / 2.0, PI / 2.0 * i, 0)
		iron.add_child(link)
	return iron
