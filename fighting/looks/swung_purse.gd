extends Object
## A purse held by its strap, ready to come down.

const PURSE := preload("res://fighting/looks/purse.gd")


static func build() -> Node3D:
	var root := Node3D.new()
	var purse: Node3D = PURSE.build()
	purse.position = Vector3(0, 0.2, 0)
	purse.rotation.z = PI
	root.add_child(purse)
	return root
