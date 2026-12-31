class_name Meshes
## The simple shapes that parts are built from. `finish` is a name from Finishes.

const EDGE := 0.014
const ROUND := 24


## `edge` is how rounded the corners are, in metres.
static func box(size: Vector3, color: Color, at := Vector3.ZERO, finish := "plain", edge := EDGE) -> MeshInstance3D:
	return _instance(RoundedBox.make(size, edge), color, at, finish)


## Leave `top` out for straight sides, or set it to 0 for a cone. Stands upright.
static func cylinder(
	radius: float, height: float, color: Color, at := Vector3.ZERO, top := -1.0, finish := "plain"
) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top < 0.0 else top
	mesh.height = height
	mesh.radial_segments = ROUND
	mesh.rings = 1
	return _instance(mesh, color, at, finish)


static func ball(radius: float, color: Color, at := Vector3.ZERO, finish := "plain") -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 16
	mesh.rings = 8
	return _instance(mesh, color, at, finish)


## A ring lying flat. `thick` is how thick the tube is.
static func ring(radius: float, thick: float, color: Color, at := Vector3.ZERO, finish := "plain") -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.outer_radius = radius
	mesh.inner_radius = radius - thick
	mesh.rings = ROUND
	mesh.ring_segments = 10
	return _instance(mesh, color, at, finish)


static func _instance(mesh: Mesh, color: Color, at: Vector3, finish: String) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = Finishes.make(finish, color)
	node.position = at
	return node
