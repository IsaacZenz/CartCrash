class_name Looks
## Builds the simple low-poly meshes for parts and people.


static func paint(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material


static func box(size: Vector3, color: Color, at := Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _instance(mesh, color, at)


static func cylinder(radius: float, height: float, color: Color, at := Vector3.ZERO, top := -1.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top < 0.0 else top
	mesh.height = height
	mesh.radial_segments = 10
	mesh.rings = 1
	return _instance(mesh, color, at)


static func ball(radius: float, color: Color, at := Vector3.ZERO) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 14
	mesh.rings = 8
	return _instance(mesh, color, at)


static func part(def: Dictionary, color: Color) -> Node3D:
	var root := Node3D.new()
	var size: Vector3 = def.size
	if def.get("kind", "") == "wheel":
		var tire := cylinder(size.y / 2.0, size.x, color)
		tire.rotation.z = PI / 2.0
		root.add_child(tire)
		# The bar across the hub makes the spin visible.
		root.add_child(box(Vector3(size.x + 0.03, 0.12, size.y * 0.75), Color("e0c068")))
		return root
	match def.get("look", "box"):
		"rod":
			var rod := cylinder(size.x / 2.0, size.z, color)
			rod.rotation.x = PI / 2.0
			root.add_child(rod)
			var tip := cylinder(size.x * 0.8, 0.3, Color("d5483e"), Vector3(0, 0, -size.z / 2.0), 0.03)
			tip.rotation.x = -PI / 2.0
			root.add_child(tip)
		"disc":
			var disc := cylinder(size.x / 2.0, size.z, color)
			disc.rotation.x = PI / 2.0
			root.add_child(disc)
			root.add_child(ball(0.09, color.darkened(0.3), Vector3(0, 0, -0.05)))
		"barrel":
			root.add_child(cylinder(size.x / 2.0, size.y, color))
			for y in [-0.22, 0.22]:
				root.add_child(cylinder(size.x / 2.0 + 0.02, 0.06, color.darkened(0.4), Vector3(0, y, 0)))
		"chair":
			root.add_child(box(Vector3(size.x, 0.1, size.z), color, Vector3(0, 0.13, 0)))
			root.add_child(box(Vector3(size.x, 0.95, 0.09), color.darkened(0.15), Vector3(0, 0.6, size.z / 2.0)))
			for x in [-0.24, 0.24]:
				for z in [-0.24, 0.24]:
					root.add_child(box(Vector3(0.08, 0.3, 0.08), color.darkened(0.35), Vector3(x, -0.04, z)))
		"slats":
			for i in 4:
				var x := (i - 1.5) * size.x / 4.0
				root.add_child(box(Vector3(size.x / 4.0 - 0.05, size.y * 0.6, size.z + 0.12 * (i % 2)), color.darkened(0.08 * (i % 3)), Vector3(x, 0.03, 0)))
			for z in [-0.35, 0.35]:
				root.add_child(box(Vector3(size.x, 0.07, 0.12), color.darkened(0.35), Vector3(0, -0.05, z)))
		"bucket":
			root.add_child(cylinder(size.x * 0.38, size.y, color, Vector3.ZERO, size.x * 0.5))
			root.add_child(cylinder(size.x * 0.53, 0.05, color.darkened(0.3), Vector3(0, size.y / 2.0, 0)))
		"toilet":
			root.add_child(cylinder(0.14, 0.35, color, Vector3(0, -0.18, -0.08), 0.24))
			root.add_child(cylinder(0.27, 0.07, color.darkened(0.12), Vector3(0, 0.03, -0.08)))
			root.add_child(box(Vector3(0.46, 0.42, 0.18), color, Vector3(0, 0.18, 0.24)))
			root.add_child(box(Vector3(0.1, 0.04, 0.04), Color("c9a227"), Vector3(-0.12, 0.28, 0.13)))
		"door":
			root.add_child(box(size, color))
			for y in [-0.36, 0.36]:
				root.add_child(box(Vector3(size.x * 0.65, size.y * 0.33, size.z + 0.03), color.darkened(0.2), Vector3(0, y, 0)))
			root.add_child(ball(0.06, Color("f0c94a"), Vector3(0.36, 0, -0.08)))
		_:
			root.add_child(box(size, color))
			if size.x > 1.0 and size.y > 0.5:
				for y in [-0.18, 0.12]:
					root.add_child(box(Vector3(size.x + 0.01, 0.03, size.z + 0.01), color.darkened(0.3), Vector3(0, y, 0)))
	return root


## The pieces of a person, sitting, facing -Z. Used on the cart and as a ragdoll.
## `to` is the piece it hangs from, `pin` where they meet, `along` which way the limb points.
## `bend` is how far it swings: one number for a ball joint, or [least, most] for a
## knee or elbow, which only folds one way. All in degrees.
static func body_plan(s: float) -> Dictionary:
	var plan := {
		hips = {at = Vector3(0, -0.24, 0), size = Vector3(0.34, 0.18, 0.24), mass = 0.18},
		chest = {at = Vector3(0, 0.03, 0), size = Vector3(0.4, 0.34, 0.25), mass = 0.24,
			to = "hips", pin = Vector3(0, -0.14, 0), along = Vector3.UP, bend = 35.0},
		head = {at = Vector3(0, 0.42, 0), size = Vector3(0.42, 0.42, 0.42), mass = 0.1,
			to = "chest", pin = Vector3(0, 0.22, 0), along = Vector3.UP, bend = 45.0},
	}
	for side in [["l", -1.0], ["r", 1.0]]:
		var x: float = side[1]
		plan["arm_" + side[0]] = {at = Vector3(0.26 * x, 0.02, -0.02), size = Vector3(0.11, 0.3, 0.12), mass = 0.05,
			to = "chest", pin = Vector3(0.25 * x, 0.16, 0), along = Vector3.DOWN, bend = 100.0}
		plan["hand_" + side[0]] = {at = Vector3(0.26 * x, -0.13, -0.18), size = Vector3(0.1, 0.1, 0.32), mass = 0.04,
			to = "arm_" + side[0], pin = Vector3(0.26 * x, -0.13, -0.02), along = Vector3.FORWARD, bend = [-85.0, 50.0]}
		plan["leg_" + side[0]] = {at = Vector3(0.11 * x, -0.27, -0.24), size = Vector3(0.14, 0.14, 0.36), mass = 0.09,
			to = "hips", pin = Vector3(0.11 * x, -0.27, -0.06), along = Vector3.FORWARD, bend = 75.0}
		plan["foot_" + side[0]] = {at = Vector3(0.11 * x, -0.45, -0.42), size = Vector3(0.13, 0.36, 0.13), mass = 0.06,
			to = "leg_" + side[0], pin = Vector3(0.11 * x, -0.27, -0.42), along = Vector3.DOWN, bend = [-40.0, 88.0]}
	for piece in plan.values():
		piece.at *= s
		piece.size *= s
		if piece.has("pin"):
			piece.pin *= s
	return plan


static func body_piece(piece: String, size: Vector3, shirt: Color, is_little: bool) -> Node3D:
	var root := Node3D.new()
	var skin := Color("f2b98c")
	match piece.get_slice("_", 0):
		"head":
			var r := size.x / 2.0
			root.add_child(ball(r, skin))
			for x in [-0.4, 0.4]:
				root.add_child(ball(r * 0.27, Color.WHITE, Vector3(x * r, r * 0.15, -r * 0.82)))
				root.add_child(ball(r * 0.13, Color("20202a"), Vector3(x * r, r * 0.15, -r * 1.06)))
			root.add_child(ball(r * 0.17, skin.darkened(0.12), Vector3(0, -r * 0.12, -r * 0.98)))
			if is_little:
				var gold := Color("ffc928")
				root.add_child(cylinder(r * 0.6, r * 0.32, gold, Vector3(0, r * 0.95, 0), r * 0.66))
				for i in 5:
					var out := Vector3(r * 0.58, r * 1.25, 0).rotated(Vector3.UP, TAU * i / 5.0 + PI / 2.0)
					root.add_child(cylinder(r * 0.16, r * 0.4, gold, out, 0.0))
				root.add_child(ball(r * 0.12, Color("d5483e"), Vector3(0, r * 0.97, -r * 0.64)))
			else:
				root.add_child(cylinder(r * 0.98, r * 0.55, shirt.darkened(0.25), Vector3(0, r * 0.72, 0), r * 0.55))
		"chest":
			root.add_child(box(size, shirt))
		"hips":
			root.add_child(box(size, Color("41506b")))
		"arm":
			root.add_child(box(size, shirt.lightened(0.15)))
			root.add_child(ball(size.x * 0.62, shirt.lightened(0.15), Vector3(0, size.y * 0.42, 0)))
		"hand":
			root.add_child(box(size, skin))
			root.add_child(ball(size.x * 0.75, skin, Vector3(0, 0, -size.z / 2.0)))
		"leg":
			root.add_child(box(size, Color("41506b")))
		"foot":
			root.add_child(box(size, Color("41506b").lightened(0.1)))
			root.add_child(box(Vector3(size.x * 1.15, size.x * 0.6, size.x * 1.9), Color("2d2f38"), Vector3(0, -size.y / 2.0, -size.x * 0.4)))
	return root


## A clean cartoon bone, for the end of an arm that came off.
static func bone(size: float) -> Node3D:
	var root := Node3D.new()
	var white := Color("fbf7ea")
	root.add_child(cylinder(size * 0.35, size * 1.8, white, Vector3(0, size * 0.7, 0)))
	for x in [-0.4, 0.4]:
		root.add_child(ball(size * 0.5, white, Vector3(x * size, size * 1.7, 0)))
	return root


static func person(def: Dictionary, shirt: Color, is_little: bool) -> Node3D:
	var root := Node3D.new()
	var plan := body_plan(def.scale)
	for piece in plan:
		var node := body_piece(piece, plan[piece].size, shirt, is_little)
		node.name = piece
		node.position = plan[piece].at
		root.add_child(node)
	return root


static func _instance(mesh: PrimitiveMesh, color: Color, at: Vector3) -> MeshInstance3D:
	mesh.material = paint(color)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	return node
