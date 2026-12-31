class_name PartLook
## Every model script in this folder starts from this one and has its own build().
## To add a new look, copy block.gd, change build(), and pick it in the part's data file.


## `finish` is what the part is made of: a name from Finishes.
static func build(_size: Vector3, _color: Color, _finish: String) -> Node3D:
	return Node3D.new()


## Lays a round shape down along Z, the way the cart is facing.
static func lay_down(node: Node3D) -> Node3D:
	node.rotation.x = PI / 2.0
	return node


## A round bar from one point to another. It gets thinner towards `end` if you give that.
static func bar(
	from: Vector3, to: Vector3, thick: float, color: Color, finish := "plain", end := -1.0
) -> Node3D:
	var way := to - from
	var node := Meshes.cylinder(thick, way.length(), color, (from + to) / 2.0, end, finish)
	node.basis = Basis(Quaternion(Vector3.UP, way.normalized()))
	return node


## A ball that is stretched to fill a box.
static func blob(size: Vector3, color: Color, at := Vector3.ZERO, finish := "plain") -> Node3D:
	var node := Meshes.ball(0.5, color, at, finish)
	node.scale = size
	return node


## Turns a round shape that was built standing up onto its side, the way a wheel stands.
static func as_wheel(wheel: Node3D) -> Node3D:
	wheel.rotation.z = PI / 2.0
	var holder := Node3D.new()
	holder.add_child(wheel)
	return holder
