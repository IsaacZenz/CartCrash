extends PartLook
## Steel spikes on a plate. A wide plate gets a whole row.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var plate := Vector3(size.x, size.y, 0.04)
	root.add_child(Meshes.box(plate, color.darkened(0.45), Vector3(0, 0, size.z / 2.0 - 0.02), finish))
	var count := maxi(roundi(size.x / 0.2), 1)
	for i in count:
		var x := (i - (count - 1) / 2.0) * size.x / count
		var spike := Meshes.cylinder(size.y * 0.36, size.z - 0.03, color, Vector3(x, 0, -0.02), 0.004, finish)
		spike.rotation.x = -PI / 2.0
		root.add_child(spike)
	return root
