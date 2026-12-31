extends PartLook
## A metal plate with a bent rim and rivets. Works as a front wall or a side.

const RIM := 0.05


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var is_side := size.z > size.x
	var width := size.z if is_side else size.x
	var thick := size.x if is_side else size.z
	root.add_child(Meshes.box(Vector3(width, size.y, thick * 0.5), color, Vector3.ZERO, finish))
	for side in [-1.0, 1.0]:
		var top := Vector3(width, RIM, thick)
		root.add_child(Meshes.box(top, color.darkened(0.2), Vector3(0, side * (size.y - RIM) / 2.0, 0), finish))
		var post := Vector3(RIM, size.y, thick)
		root.add_child(Meshes.box(post, color.darkened(0.2), Vector3(side * (width - RIM) / 2.0, 0, 0), finish))
		for i in 5:
			var at := Vector3((i - 2) * width * 0.22, side * (size.y / 2.0 - RIM / 2.0), -thick / 2.0)
			root.add_child(Meshes.ball(0.014, color.darkened(0.35), at, finish))
	if is_side:
		root.rotation.y = PI / 2.0
	var holder := Node3D.new()
	holder.add_child(root)
	return holder
