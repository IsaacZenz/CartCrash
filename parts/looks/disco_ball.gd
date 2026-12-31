extends PartLook
## A ball covered in little mirrors.

const ROWS := 8
const TINTS: Array[Color] = [Color("ffffff"), Color("8fd0ff"), Color("ff9ad5"), Color("fff0a0"), Color("8a96a0")]


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var radius := size.x * 0.47
	root.add_child(Meshes.ball(radius * 0.97, Color("44484c"), Vector3.ZERO, "metal"))
	for row in ROWS:
		var up := PI * (row + 0.5) / ROWS - PI / 2.0
		var count := maxi(roundi(ROWS * 2.0 * cos(up)), 3)
		for i in count:
			var way := Vector3(cos(up), sin(up), 0).rotated(Vector3.UP, TAU * i / count)
			var shade: Color = TINTS[(i * 3 + row * 5) % TINTS.size()]
			var tile := Meshes.box(Vector3(0.105, 0.105, 0.02), color.lerp(shade, 0.35), way * radius, finish, 0.002)
			tile.rotation = Vector3(-up, PI / 2.0 + TAU * i / count, 0)
			root.add_child(tile)
	root.add_child(Meshes.cylinder(0.04, 0.05, Color("a9adb0"), Vector3(0, size.y / 2.0 - 0.01, 0), -1.0, "metal"))
	return root
