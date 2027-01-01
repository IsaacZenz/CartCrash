extends Object
## A wide straw hat, and a piece of straw to chew on.

const STRAW := Color("dcb95f")
const BAND := Color("8d2f25")


static func dress(model: PersonModel, _number: int) -> void:
	var hat := Node3D.new()
	hat.position = Vector3(0, 0.165, -0.03)
	hat.scale = Vector3.ONE * 1.13
	hat.rotation.x = -0.12
	hat.add_child(Meshes.cylinder(0.235, 0.014, STRAW, Vector3.ZERO, 0.215, "fabric"))
	hat.add_child(Meshes.cylinder(0.118, 0.1, STRAW, Vector3(0, 0.05, 0), 0.095, "fabric"))
	hat.add_child(Meshes.cylinder(0.121, 0.028, BAND, Vector3(0, 0.02, 0), 0.115, "fabric"))
	model.put_on_hat(hat)
	var straw := Meshes.cylinder(0.003, 0.13, STRAW, Vector3(0.045, 0.045, -0.17))
	straw.rotation = Vector3(-1.2, -0.5, 0)
	model.add_to_head(straw)
