extends PartLook
## A panel of boards nailed to battens. The boards run along whichever way is longer.

const BOARD := 0.24
const GAP := 0.012
const NAIL := Color("55504a")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	# Build it facing Z, then turn it if it is a side panel.
	var is_side := size.z > size.x
	var width := size.z if is_side else size.x
	var thick := (size.x if is_side else size.z) * 0.5
	var count := maxi(roundi(size.y / BOARD), 1)
	for i in count:
		var y := (i + 0.5) * size.y / count - size.y / 2.0
		var shade := color.darkened(0.12 * (i % 2)).lightened(0.05 * (i % 3))
		var board := Vector3(width + 0.04 * (i % 2), size.y / count - GAP, thick)
		root.add_child(Meshes.box(board, shade, Vector3(0.02 * (i % 3 - 1), y, -thick / 2.0), finish))
		for x in [-0.36, 0.36]:
			root.add_child(Meshes.ball(0.011, NAIL, Vector3(x * width, y, -thick), "metal"))
	for x in [-0.36, 0.36]:
		var batten := Vector3(0.09, size.y * 0.96, thick)
		root.add_child(Meshes.box(batten, color.darkened(0.25), Vector3(x * width, 0, thick / 2.0), finish))
	if is_side:
		root.rotation.y = PI / 2.0
	return _in_holder(root)


static func _in_holder(node: Node3D) -> Node3D:
	var holder := Node3D.new()
	holder.add_child(node)
	return holder
