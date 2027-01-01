class_name ShellLook
## What flies out of the big weapons. Points along -Z.

const IRON := Color("2f3235")
const BRASS := Color("c49a3c")
const STEEL := Color("9aa1a6")
const WOOD := Color("8a6440")


static func build(kind: ShellKind) -> Node3D:
	match kind.look:
		"harpoon":
			return harpoon(1.3)
		"shell":
			return _shell(kind.radius)
	return Meshes.ball(kind.radius, IRON, Vector3.ZERO, "metal")


## Its tip is at the front of `length`. The gun has one too, until it fires.
static func harpoon(length: float) -> Node3D:
	var root := Node3D.new()
	var tip := Vector3(0, 0, -0.1)
	root.add_child(PartLook.bar(tip + Vector3(0, 0, length), tip, 0.022, WOOD, "wood"))
	root.add_child(PartLook.bar(tip + Vector3(0, 0, 0.16), tip + Vector3(0, 0, -0.14), 0.05, STEEL, "metal", 0.002))
	for i in 3:
		var out := Vector3.UP.rotated(Vector3.BACK, TAU / 3.0 * i) * 0.11
		root.add_child(PartLook.bar(tip, tip + out + Vector3(0, 0, 0.2), 0.014, STEEL, "metal", 0.002))
	root.add_child(PartLook.lay_down(Meshes.ring(0.05, 0.015, STEEL, tip + Vector3(0, 0, length), "metal")))
	return root


static func _shell(radius: float) -> Node3D:
	var root := Node3D.new()
	root.add_child(PartLook.bar(Vector3(0, 0, 0.3), Vector3(0, 0, -0.1), radius, BRASS, "metal"))
	root.add_child(PartLook.bar(Vector3(0, 0, -0.1), Vector3(0, 0, -0.35), radius, IRON, "metal", 0.01))
	return root
