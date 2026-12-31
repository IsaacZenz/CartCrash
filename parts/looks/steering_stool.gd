extends PartLook
## A stool with a steering wheel on a post, just where the driver's hands are.

const IRON := Color("4a4a4c")
const HANDS := Vector3(0, 0.5, -0.42)


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(load("res://parts/looks/stool.gd").build(size, color, finish))
	var wheel := Meshes.ring(0.19, 0.03, IRON, HANDS, "rubber")
	wheel.rotation.x = 0.9
	for turn in [0.0, PI / 2.0]:
		var spoke := Meshes.box(Vector3(0.34, 0.015, 0.03), IRON, Vector3.ZERO, "metal", 0.005)
		spoke.rotation.y = turn
		wheel.add_child(spoke)
	root.add_child(wheel)
	var post := Meshes.cylinder(0.02, 0.68, IRON, Vector3(0, 0.16, -0.48), -1.0, "metal")
	post.rotation.x = 0.17
	root.add_child(post)
	return root
