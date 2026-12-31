extends Object
## Old-timey British police: a tall helmet with a silver star, and a shiny belt.

const NAVY := Color("1b2136")
const SILVER := Color("d5dade")


static func dress(model: PersonModel, _number: int) -> void:
	var hat := Node3D.new()
	hat.position = Vector3(0, 0.155, -0.03)
	hat.scale = Vector3.ONE * 1.12
	hat.rotation.x = -0.1
	hat.add_child(Meshes.cylinder(0.135, 0.018, NAVY, Vector3.ZERO, 0.12, "fabric"))
	hat.add_child(Meshes.cylinder(0.113, 0.1, NAVY, Vector3(0, 0.055, 0), 0.098, "fabric"))
	hat.add_child(Meshes.cylinder(0.116, 0.02, SILVER.darkened(0.6), Vector3(0, 0.02, 0), -1.0, "rubber"))
	var dome := Meshes.ball(0.098, NAVY, Vector3(0, 0.105, 0), "fabric")
	dome.scale.y = 1.15
	hat.add_child(dome)
	hat.add_child(Meshes.ball(0.017, SILVER, Vector3(0, 0.228, 0), "gold"))
	for i in 3:
		var ray := Meshes.box(Vector3(0.075, 0.018, 0.014), SILVER, Vector3(0, 0.075, -0.106), "metal", 0.004)
		ray.rotation.z = PI * i / 3.0
		hat.add_child(ray)
	model.put_on_hat(hat)
