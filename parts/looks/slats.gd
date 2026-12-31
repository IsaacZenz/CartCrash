extends PartLook
## Uneven boards nailed across two beams.


static func build(size: Vector3, color: Color) -> Node3D:
	var root := Node3D.new()
	for i in 4:
		var x := (i - 1.5) * size.x / 4.0
		var board := Vector3(size.x / 4.0 - 0.05, size.y * 0.6, size.z + 0.12 * (i % 2))
		root.add_child(Meshes.box(board, color.darkened(0.08 * (i % 3)), Vector3(x, 0.03, 0)))
	for z in [-0.35, 0.35]:
		root.add_child(Meshes.box(Vector3(size.x, 0.07, 0.12), color.darkened(0.35), Vector3(0, -0.05, z)))
	return root
