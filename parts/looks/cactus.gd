extends PartLook
## A cactus in its pot, pointed at whoever comes closer.

const POT := Color("b5653a")
const THORN := Color("f1ead0")
const FLOWER := Color("e2559a")


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var plant := Node3D.new()
	var radius := size.x * 0.3
	var bottom := -size.z / 2.0
	plant.add_child(Meshes.cylinder(radius * 0.95, 0.2, POT, Vector3(0, bottom + 0.1, 0), radius * 1.3, "plain"))
	plant.add_child(Meshes.ring(radius * 1.4, 0.04, POT.darkened(0.1), Vector3(0, bottom + 0.2, 0), "plain"))
	_stem(plant, Vector3(0, bottom + 0.2, 0), Vector3(0, size.z / 2.0 - radius, 0), radius, color, finish)
	for side: float in [-1.0, 1.0]:
		var elbow := Vector3(side * size.x * 0.52, 0.02 + side * 0.09, 0)
		plant.add_child(bar(Vector3(0, elbow.y, 0), elbow, radius * 0.5, color, finish))
		_stem(plant, elbow, elbow + Vector3(0, 0.2, 0), radius * 0.5, color, finish)
	plant.add_child(blob(Vector3(0.1, 0.07, 0.1), FLOWER, Vector3(0, size.z / 2.0, 0)))
	plant.rotation.x = -PI / 2.0
	var holder := Node3D.new()
	holder.add_child(plant)
	return holder


## One arm of the cactus, with a round top and thorns all around.
static func _stem(plant: Node3D, from: Vector3, to: Vector3, radius: float, color: Color, finish: String) -> void:
	plant.add_child(bar(from, to, radius, color, finish))
	plant.add_child(Meshes.ball(radius, color, to, finish))
	for i in 12:
		var way := Vector3.RIGHT.rotated(Vector3.UP, i * 2.4)
		var at := from.lerp(to, (i + 0.5) / 12.0) + way * radius * 0.95
		plant.add_child(bar(at, at + way * 0.06 + Vector3(0, 0.02, 0), 0.006, THORN, "plain", 0.001))
