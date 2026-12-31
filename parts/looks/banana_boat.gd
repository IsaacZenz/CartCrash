extends PartLook
## A piece of a banana boat: fat yellow tubes side by side, with brown bands around them.

const TUBES := 5
const BAND := Color("5a3d1c")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var wide := size.x / TUBES
	for i in TUBES:
		var x := (i - (TUBES - 1) / 2.0) * wide
		var shade := color.darkened(0.05 * (i % 2))
		root.add_child(_tube(Vector3(wide * 1.08, size.y, size.z), shade, x, finish))
	for z in [-0.3, 0.3]:
		for i in TUBES:
			var x := (i - (TUBES - 1) / 2.0) * wide
			var band := _tube(Vector3(wide * 1.11, size.y * 1.04, 0.05), BAND, x, finish)
			band.position.z = z * size.z
			root.add_child(band)
	return root


## A round tube, pressed flat until it is as high as the base.
static func _tube(size: Vector3, color: Color, x: float, finish: String) -> Node3D:
	var tube := lay_down(Meshes.cylinder(size.x / 2.0, size.z, color, Vector3.ZERO, -1.0, finish))
	var holder := Node3D.new()
	holder.position.x = x
	holder.scale.y = size.y / size.x
	holder.add_child(tube)
	return holder
