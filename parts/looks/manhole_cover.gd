extends PartLook
## A round iron lid from the street, with a pattern of studs.

const STUDS := 16


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x / 2.0
	root.add_child(lay_down(Meshes.cylinder(radius, size.z * 0.7, color, Vector3.ZERO, -1.0, finish)))
	for side: float in [-1.0, 1.0]:
		var z := side * size.z * 0.36
		root.add_child(lay_down(Meshes.ring(radius * 0.98, 0.035, color.lightened(0.15), Vector3(0, 0, z), finish)))
		root.add_child(lay_down(Meshes.ring(radius * 0.5, 0.03, color.lightened(0.15), Vector3(0, 0, z), finish)))
		for i in STUDS:
			var out := radius * (0.72 if i % 2 else 0.28)
			var at := Vector3(out, 0, z).rotated(Vector3.BACK, TAU * i / STUDS)
			root.add_child(Meshes.box(Vector3(0.07, 0.07, 0.025), color.lightened(0.2), at, finish, 0.008))
	return root
