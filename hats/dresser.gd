class_name Dresser
extends Node3D
## A small dresser with some of your hats on top. It faces +Z, like the mirror next to it.

const WOOD := Color("8a5a2c")
const WIDE := 0.95
const TALL := 0.86
const DEEP := 0.42
const SPOTS: Array[Vector3] = [Vector3(-0.27, TALL + 0.02, 0.02), Vector3(0.24, TALL + 0.02, 0.0)]
## How long a hat may be to fit on it, in metres.
const ROOM := 0.36

var _hats := Node3D.new()
var _shown: Array = []


func _init() -> void:
	add_child(Meshes.box(Vector3(WIDE, TALL - 0.1, DEEP), WOOD, Vector3(0, TALL / 2.0 + 0.03, 0), "wood", 0.02))
	add_child(Meshes.box(Vector3(WIDE + 0.08, 0.05, DEEP + 0.06), WOOD.darkened(0.2), Vector3(0, TALL, 0), "wood", 0.015))
	for i in 3:
		var y := 0.2 + i * 0.235
		add_child(Meshes.box(Vector3(WIDE - 0.1, 0.2, 0.03), WOOD.lightened(0.08), Vector3(0, y, DEEP / 2.0), "wood", 0.012))
		for x: float in [-0.22, 0.22]:
			add_child(Meshes.ball(0.022, Color("dba728"), Vector3(x, y, DEEP / 2.0 + 0.03), "gold"))
	for x: float in [-0.4, 0.4]:
		for z: float in [-0.15, 0.15]:
			add_child(Meshes.cylinder(0.022, 0.1, WOOD.darkened(0.3), Vector3(x, 0.05, z), 0.032, "wood"))
	# Something of yours always sticks out of a drawer.
	add_child(PartLook.blob(Vector3(0.2, 0.07, 0.07), Color("b9302b"), Vector3(0.12, 0.54, DEEP / 2.0 + 0.03), "fabric"))
	add_child(_hats)


## The newest hats that you don't wear yourself.
func lay_out(wardrobe: Wardrobe) -> void:
	var hats := wardrobe.owned.keys().filter(func(item: String) -> bool:
		return Vanity.slot(item) == Vanity.Slot.HAT and item not in wardrobe.wearing.values())
	hats = hats.slice(-SPOTS.size())
	if hats == _shown:
		return
	_shown = hats
	for old in _hats.get_children():
		old.queue_free()
	for i in hats.size():
		var hat := Vanity.build(hats[i])
		hat.position = SPOTS[i]
		hat.rotation.y = PI + 0.4 - i * 0.7
		hat.scale = Vector3.ONE * minf(1.0, ROOM / _length(hat))
		_hats.add_child(hat)


func _length(model: Node3D) -> float:
	var longest := 0.1
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var box := mesh.get_aabb()
		longest = maxf(longest, maxf(box.size.x * mesh.scale.x, box.size.z * mesh.scale.z))
	return longest
