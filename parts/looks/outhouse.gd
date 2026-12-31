extends PartLook
## A little wooden house with a moon in the door.

const BOARDS := 5
const ROOF := Color("5b4a3c")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var walls := size.y * 0.86
	var y := -size.y / 2.0 + walls / 2.0
	var wide := size.x * 0.9
	for i in BOARDS:
		var x := (i - (BOARDS - 1) / 2.0) * wide / BOARDS
		var board := Vector3(wide / BOARDS - 0.008, walls, 0.05)
		for side: float in [-1.0, 1.0]:
			var shade := color.darkened(0.1 * ((i + int(side)) % 3))
			root.add_child(Meshes.box(board, shade, Vector3(x, y, side * wide / 2.0), finish))
			var wall := Meshes.box(board, shade, Vector3(side * wide / 2.0, y, x), finish)
			wall.rotation.y = PI / 2.0
			root.add_child(wall)
	var front := -wide / 2.0 - 0.04
	root.add_child(Meshes.box(Vector3(wide * 0.66, walls * 0.86, 0.04), color.lightened(0.12),
		Vector3(0, y - 0.03, front), finish))
	root.add_child(Meshes.ball(0.03, Color("3a3a3a"), Vector3(wide * 0.25, y, front - 0.04), "metal"))
	root.add_child(lay_down(Meshes.cylinder(0.09, 0.012, Color("17130f"), Vector3(0, y + walls * 0.27, front - 0.02))))
	root.add_child(lay_down(Meshes.cylinder(0.075, 0.016, color.lightened(0.12),
		Vector3(0.045, y + walls * 0.28, front - 0.02), -1.0, finish)))
	var roof := Meshes.box(Vector3(size.x * 1.08, 0.06, size.z * 1.12), ROOF, Vector3(0, size.y / 2.0 - 0.12, 0), finish)
	roof.rotation.x = 0.16
	root.add_child(roof)
	return root
