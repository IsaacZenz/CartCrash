class_name PuppetShape
## The carved shape of Professor Probably's head. Any piece of its skin can be made by itself, a bit
## further out if you like. That is how the hair, the eyebrows and the jaw fit exactly.
##
## Directions are in degrees: `aside` is 0 at the nose and 180 at the back, `up` is 90 at the top.

const HALF := Vector3(0.108, 0.155, 0.122)
## Where it sticks out or goes in: [aside, up, how wide, how high, how far out in metres]. Everything
## is there on both sides.
const BUMPS := [
	# The nose: the bridge, the tip and the nostrils.
	[0.0, 6.0, 6.0, 13.0, 0.012], [0.0, -7.0, 7.0, 6.0, 0.026], [8.0, -10.0, 5.0, 4.5, 0.008],
	# Eye sockets, and the brow above them.
	[21.0, 11.0, 11.0, 8.0, -0.012], [20.0, 25.0, 16.0, 6.0, 0.007],
	# Round cheeks and a strong chin.
	[33.0, -12.0, 11.0, 9.0, 0.011], [0.0, -47.0, 20.0, 11.0, 0.017], [0.0, -24.0, 15.0, 6.0, 0.005],
	# The cheeks go in below the bones, and so does the neck.
	[62.0, -30.0, 22.0, 16.0, -0.008], [180.0, -45.0, 70.0, 22.0, -0.02],
]


## The spot on the skin in this direction, `lift` metres above it.
static func spot(aside: float, up: float, lift := 0.0) -> Vector3:
	var a := deg_to_rad(aside)
	var u := deg_to_rad(up)
	var way := Vector3(sin(a) * cos(u), sin(u), -cos(a) * cos(u))
	var out := lift
	for bump: Array in BUMPS:
		var off_side: float = (absf(aside) - bump[0]) / bump[2]
		var off_up: float = (up - bump[1]) / bump[3]
		out += bump[4] * exp(-0.5 * (off_side * off_side + off_up * off_up))
	return way * HALF + way * out


## A piece of skin from one side to the other. `low` and `high` get `aside` and say where it starts and
## ends. `paint` gets `aside` and `up` and gives the color there.
static func piece(
	sides: Vector2, low: Callable, high: Callable, paint: Callable, lift := 0.0, steps := Vector2i(24, 12)
) -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(0)
	for i in steps.x + 1:
		var aside := lerpf(sides.x, sides.y, i / float(steps.x))
		for j in steps.y + 1:
			var up := lerpf(low.call(aside), high.call(aside), j / float(steps.y))
			tool.set_color(paint.call(aside, up))
			tool.add_vertex(spot(aside, up, lift))
	for i in steps.x:
		for j in steps.y:
			var first := i * (steps.y + 1) + j
			for corner: int in [0, 1, steps.y + 1, 1, steps.y + 2, steps.y + 1]:
				tool.add_index(first + corner)
	tool.generate_normals()
	var node := MeshInstance3D.new()
	node.mesh = tool.commit()
	node.material_override = Finishes.make("ceramic", Color.WHITE)
	node.material_override.roughness = 0.38
	node.material_override.vertex_color_use_as_albedo = true
	node.material_override.vertex_color_is_srgb = true
	node.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	return node
