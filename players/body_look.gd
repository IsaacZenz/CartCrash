class_name BodyLook
## The model for each piece of a person.


static func piece(piece_name: String, size: Vector3, shirt: Color, is_little: bool) -> Node3D:
	var root := Node3D.new()
	var skin := Color("f2b98c")
	match piece_name.get_slice("_", 0):
		"head":
			var r := size.x / 2.0
			root.add_child(Meshes.ball(r, skin))
			for x in [-0.4, 0.4]:
				root.add_child(Meshes.ball(r * 0.27, Color.WHITE, Vector3(x * r, r * 0.15, -r * 0.82)))
				root.add_child(Meshes.ball(r * 0.13, Color("20202a"), Vector3(x * r, r * 0.15, -r * 1.06)))
			root.add_child(Meshes.ball(r * 0.17, skin.darkened(0.12), Vector3(0, -r * 0.12, -r * 0.98)))
			if is_little:
				var gold := Color("ffc928")
				root.add_child(Meshes.cylinder(r * 0.6, r * 0.32, gold, Vector3(0, r * 0.95, 0), r * 0.66))
				for i in 5:
					var out := Vector3(r * 0.58, r * 1.25, 0).rotated(Vector3.UP, TAU * i / 5.0 + PI / 2.0)
					root.add_child(Meshes.cylinder(r * 0.16, r * 0.4, gold, out, 0.0))
				root.add_child(Meshes.ball(r * 0.12, Color("d5483e"), Vector3(0, r * 0.97, -r * 0.64)))
			else:
				root.add_child(Meshes.cylinder(r * 0.98, r * 0.55, shirt.darkened(0.25), Vector3(0, r * 0.72, 0), r * 0.55))
		"chest":
			root.add_child(Meshes.box(size, shirt))
		"hips":
			root.add_child(Meshes.box(size, Color("41506b")))
		"arm":
			root.add_child(Meshes.box(size, shirt.lightened(0.15)))
			root.add_child(Meshes.ball(size.x * 0.62, shirt.lightened(0.15), Vector3(0, size.y * 0.42, 0)))
		"hand":
			root.add_child(Meshes.box(size, skin))
			root.add_child(Meshes.ball(size.x * 0.75, skin, Vector3(0, 0, -size.z / 2.0)))
		"leg":
			root.add_child(Meshes.box(size, Color("41506b")))
		"foot":
			root.add_child(Meshes.box(size, Color("41506b").lightened(0.1)))
			root.add_child(Meshes.box(Vector3(size.x * 1.15, size.x * 0.6, size.x * 1.9), Color("2d2f38"), Vector3(0, -size.y / 2.0, -size.x * 0.4)))
	return root


## A clean cartoon bone, for the end of an arm that came off.
static func bone(size: float) -> Node3D:
	var root := Node3D.new()
	var white := Color("fbf7ea")
	root.add_child(Meshes.cylinder(size * 0.35, size * 1.8, white, Vector3(0, size * 0.7, 0)))
	for x in [-0.4, 0.4]:
		root.add_child(Meshes.ball(size * 0.5, white, Vector3(x * size, size * 1.7, 0)))
	return root
