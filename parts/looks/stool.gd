extends PartLook
## A round wooden stool with four splayed legs.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(size.x * 0.42, 0.05, color, Vector3(0, size.y / 2.0 - 0.025, 0), -1.0, finish))
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			var leg := Meshes.cylinder(0.02, size.y, color.darkened(0.2), Vector3(x * 0.14, -0.02, z * 0.14), 0.026, finish)
			leg.rotation = Vector3(-z * 0.16, 0, x * 0.16)
			root.add_child(leg)
	root.add_child(Meshes.ring(0.19, 0.022, color.darkened(0.25), Vector3(0, -0.05, 0), finish))
	return root
