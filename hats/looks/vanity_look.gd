class_name VanityLook
extends PartLook
## Every file in this folder starts from this one. Each function in them builds one vanity item and
## has the name it goes by in Vanity.ITEMS.
##
## Everything faces -Z. Where the middle of an item goes depends on its slot, see Fit:
## a hat is built around the middle of its rim, with the top of the head at TOP. Something for the
## face starts between the eyes, for the neck in the middle of the collar, and for the back
## between the shoulder blades, sticking out towards +Z.

## How wide the head is at the rim of a hat, from the middle, and how high it goes above that.
const HEAD := 0.107
const TOP := 0.095
const BLACK := Color("1f1d20")
const GOLD := Color("dba728")
const RED := Color("b9302b")
const WHITE := Color("f1ece0")


static func group(things: Array) -> Node3D:
	var root := Node3D.new()
	for thing: Node3D in things:
		root.add_child(thing)
	return root


static func turned(thing: Node3D, turn: Vector3) -> Node3D:
	thing.rotation = turn
	return thing


static func moved(thing: Node3D, at: Vector3) -> Node3D:
	thing.position = at
	return thing


## The upper half of a ball. `tall` stretches it.
static func dome(radius: float, tall: float, color: Color, at := Vector3.ZERO, finish := "plain") -> Node3D:
	var node := Meshes.ball(radius, color, at, finish)
	node.mesh.is_hemisphere = true
	node.mesh.height = radius
	node.mesh.radial_segments = 24
	node.scale.y = tall / radius
	return node


## Any flat shape, standing up and facing -Z.
static func plate(flat: PackedVector2Array, thick: float, color: Color, at := Vector3.ZERO,
	finish := "plain") -> Node3D:
	var node := MeshInstance3D.new()
	node.mesh = CutOut.make(flat, thick)
	node.material_override = Finishes.make(finish, color)
	node.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	node.position = at
	return node


static func star(points: int, outer: float, inner: float) -> PackedVector2Array:
	var flat := PackedVector2Array()
	for i in points * 2:
		flat.append(Vector2.UP.rotated(PI * i / points) * -(outer if i % 2 == 0 else inner))
	return flat


static func heart(size: float) -> PackedVector2Array:
	var flat := PackedVector2Array()
	for i in 24:
		var t := TAU * i / 24.0
		var y := 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)
		flat.append(Vector2(16.0 * pow(sin(t), 3.0), y) * size / 17.0)
	return flat


## Makes something shine by itself.
static func glowing(thing: MeshInstance3D, strength := 1.0) -> MeshInstance3D:
	thing.material_override.emission_enabled = true
	thing.material_override.emission = thing.material_override.albedo_color
	thing.material_override.emission_energy_multiplier = strength
	return thing


static func see_through(thing: MeshInstance3D, share: float) -> MeshInstance3D:
	thing.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	thing.material_override.albedo_color.a = share
	return thing


## Keeps turning around the way up. `turns` is per second.
static func spinning(things: Array, turns: float, at := Vector3.ZERO) -> Node3D:
	var spinner := Spinner.new(turns)
	# A Spinner turns around its X axis, so that has to point up.
	var upright := group(things)
	upright.rotation.z = -PI / 2.0
	spinner.add_child(upright)
	var holder := group([spinner])
	holder.rotation.z = PI / 2.0
	holder.position = at
	return holder
