extends PartLook
## A tire with a bar across the hub, so you can see it spin.


static func build(size: Vector3, color: Color) -> Node3D:
	var root := Node3D.new()
	var tire := Meshes.cylinder(size.y / 2.0, size.x, color)
	tire.rotation.z = PI / 2.0
	root.add_child(tire)
	root.add_child(Meshes.box(Vector3(size.x + 0.03, 0.12, size.y * 0.75), Color("e0c068")))
	return root
