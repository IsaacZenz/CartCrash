extends PartLook
## A fat sack of sand, tied at both ends.


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var body := Meshes.ball(0.5, color, Vector3.ZERO, finish)
	body.scale = Vector3(size.x * 0.94, size.y, size.z)
	root.add_child(body)
	root.add_child(Meshes.box(size * Vector3(0.7, 0.8, 0.8), color.darkened(0.06), Vector3.ZERO, finish, 0.09))
	for end in [-1.0, 1.0]:
		var ear := Meshes.cylinder(0.03, 0.09, color.darkened(0.12), Vector3(end * size.x * 0.46, 0, 0), 0.07, finish)
		ear.rotation.z = -end * PI / 2.0
		root.add_child(ear)
	return root
