extends PartLook
## A mast with a long arm, and a wrecking ball on a chain. During a run CraneBall takes the place of
## "Ball". These numbers go with `muzzle` and `ball_rope` in the part's data.

const CHAIN := Color("55595d")
const BALL := Color("3b3e42")
const ARM := 1.9
const DROP := 1.25
const BALL_RADIUS := 0.3


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	var base := -size.y / 2.0
	var top := size.y / 2.0
	var hook := Vector3(0, top, -ARM)
	root.add_child(Meshes.box(Vector3(size.x, 0.1, size.z), color.darkened(0.45), Vector3(0, base + 0.05, 0), finish))
	# A lattice: four posts with slanted bars in between.
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var foot := Vector3(x * 0.11, base, z * 0.11)
			root.add_child(bar(foot, Vector3(foot.x, top, foot.z), 0.022, color, finish))
		_lattice(root, Vector3(x * 0.11, base + 0.1, 0.11), Vector3(x * 0.11, top, -0.11), 6, color)
		var tail := Vector3(x * 0.11, top - 0.02, 0.28)
		root.add_child(bar(tail, hook + Vector3(x * 0.03, 0.03, 0), 0.022, color, finish))
		root.add_child(bar(Vector3(x * 0.1, top - 0.35, -0.1), Vector3(x * 0.07, top, -0.9), 0.018, color, finish))
	for i in 8:
		var along := Vector3(0, top + 0.01, -i * ARM / 8.0)
		var wide := lerpf(0.11, 0.03, i / 8.0)
		root.add_child(bar(along + Vector3(-wide, 0, 0), along + Vector3(wide, 0, -ARM / 8.0), 0.014, color, finish))
	root.add_child(Meshes.box(Vector3(0.28, 0.2, 0.2), color.darkened(0.45), Vector3(0, top - 0.03, 0.27), finish))
	root.add_child(bar(hook + Vector3(-0.06, 0, 0), hook + Vector3(0.06, 0, 0), 0.07, CHAIN, "metal"))
	var ball := Node3D.new()
	ball.name = "Ball"
	ball.add_child(bar(hook, hook + Vector3.DOWN * DROP, 0.03, CHAIN, "metal"))
	ball.add_child(Meshes.ball(BALL_RADIUS, BALL, hook + Vector3.DOWN * DROP, "metal"))
	root.add_child(ball)
	return root


static func _lattice(root: Node3D, from: Vector3, to: Vector3, steps: int, color: Color) -> void:
	for i in steps:
		var low := lerpf(from.y, to.y, float(i) / steps)
		var high := lerpf(from.y, to.y, (i + 1.0) / steps)
		var near := from.z if i % 2 == 0 else to.z
		root.add_child(bar(Vector3(from.x, low, near), Vector3(from.x, high, from.z + to.z - near), 0.014, color, "metal"))
