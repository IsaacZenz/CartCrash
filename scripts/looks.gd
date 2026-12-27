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
		_:
			root.add_child(box(size, color))
			if size.x > 1.0 and size.y > 0.5:
				for y in [-0.18, 0.12]:
					root.add_child(box(Vector3(size.x + 0.01, 0.03, size.z + 0.01), color.darkened(0.3), Vector3(0, y, 0)))
	return root


## The pieces of a person, sitting, facing -Z. Used on the cart and as a ragdoll.
static func body_plan(s: float) -> Dictionary:
	return {
		torso = {at = Vector3(0, -0.05, 0) * s, size = Vector3(0.42, 0.5, 0.28) * s, mass = 0.4},
		head = {at = Vector3(0, 0.42, 0) * s, size = Vector3(0.44, 0.44, 0.44) * s, mass = 0.16, pin = Vector3(0, 0.2, 0) * s},
		arm_l = {at = Vector3(-0.28, 0.0, -0.12) * s, size = Vector3(0.12, 0.14, 0.42) * s, mass = 0.1, pin = Vector3(-0.27, 0.12, 0) * s},
		arm_r = {at = Vector3(0.28, 0.0, -0.12) * s, size = Vector3(0.12, 0.14, 0.42) * s, mass = 0.1, pin = Vector3(0.27, 0.12, 0) * s},
		leg_l = {at = Vector3(-0.12, -0.32, -0.25) * s, size = Vector3(0.15, 0.16, 0.5) * s, mass = 0.12, pin = Vector3(-0.12, -0.3, -0.05) * s},
		leg_r = {at = Vector3(0.12, -0.32, -0.25) * s, size = Vector3(0.15, 0.16, 0.5) * s, mass = 0.12, pin = Vector3(0.12, -0.3, -0.05) * s},
	}


static func body_piece(piece: String, size: Vector3, shirt: Color, is_little: bool) -> Node3D:
	var root := Node3D.new()
	var skin := Color("f2b98c")
	match piece:
		"head":
			var r := size.x / 2.0
			root.add_child(ball(r, skin))
			for x in [-0.4, 0.4]:
				root.add_child(ball(r * 0.27, Color.WHITE, Vector3(x * r, r * 0.15, -r * 0.82)))
				root.add_child(ball(r * 0.13, Color("20202a"), Vector3(x * r, r * 0.15, -r * 1.06)))
			if is_little:
				root.add_child(cylinder(r * 0.12, r * 0.5, Color("7d5230"), Vector3(0, r * 1.1, 0), r * 0.05))
			else:
				root.add_child(cylinder(r * 0.98, r * 0.55, shirt.darkened(0.25), Vector3(0, r * 0.72, 0), r * 0.55))
		"torso":
			root.add_child(box(size, shirt))
		"arm_l", "arm_r":
			root.add_child(box(size, shirt.lightened(0.15)))
			root.add_child(ball(size.x * 0.7, skin, Vector3(0, 0, -size.z / 2.0)))
		_:
			root.add_child(box(size, Color("41506b")))
	return root


static func person(def: Dictionary, shirt: Color, is_little: bool) -> Node3D:
	var root := Node3D.new()
	var plan := body_plan(def.scale)
	for piece in plan:
		var node := body_piece(piece, plan[piece].size, shirt, is_little)
		node.position = plan[piece].at
		root.add_child(node)
	return root


static func _instance(mesh: PrimitiveMesh, color: Color, at: Vector3) -> MeshInstance3D:
	mesh.material = paint(color)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	return node
