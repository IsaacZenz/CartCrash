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
