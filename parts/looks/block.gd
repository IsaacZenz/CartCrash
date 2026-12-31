extends PartLook
## A plain block with softened edges.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	return Meshes.box(size, color, Vector3.ZERO, finish)
