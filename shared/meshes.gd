class_name Meshes
## Simple low-poly shapes that everything else is built from.


static func paint(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material


static func box(size: Vector3, color: Color, at := Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _instance(mesh, color, at)


## Leave `top` out for straight sides, or set it to 0 for a cone.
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


## A rounded tube, standing upright.
static func capsule(radius: float, height: float, color: Color, at := Vector3.ZERO) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = maxf(height, radius * 2.0)
	mesh.radial_segments = 12
	mesh.rings = 4
	return _instance(mesh, color, at)


static func _instance(mesh: PrimitiveMesh, color: Color, at: Vector3) -> MeshInstance3D:
	mesh.material = paint(color)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	return node
