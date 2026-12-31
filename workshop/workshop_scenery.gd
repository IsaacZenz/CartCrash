class_name WorkshopScenery
extends Node3D
## The stand that holds the cart up, and some things lying around.

const STEEL := Color("5d6468")
const WOOD := Color("a47a4b")
## Parts standing around for looks: name, place, turn.
const CLUTTER := [
	["barrel", Vector3(-4.6, 0.38, -1.4), Vector3.ZERO], ["barrel", Vector3(-5.1, 0.38, -0.8), Vector3.ZERO],
	["tractor_tire", Vector3(-4.8, 0.5, 0.6), Vector3(0, 0.3, 0.25)],
	["crate", Vector3(-4.5, 0.28, 2.2), Vector3(0, 0.4, 0)],
	["crate", Vector3(-4.6, 0.82, 2.2), Vector3(0, 0.1, 0)], ["fridge", Vector3(4.9, 0.6, -2.4), Vector3(0, -1.2, 0)],
	["toilet", Vector3(4.7, 0.35, 0.9), Vector3(0, -1.9, 0)],
]


func _init(deck_height: float) -> void:
	var top := deck_height - 0.13
	add_child(Meshes.cylinder(0.09, top, STEEL, Vector3(0, top / 2.0, 0), -1.0, "metal"))
	add_child(Meshes.box(Vector3(0.9, 0.05, 0.9), STEEL, Vector3(0, 0.03, 0), "metal"))
	add_child(Meshes.box(Vector3(0.5, 0.04, 1.5), STEEL, Vector3(0, top, 0), "metal"))
	_add_bench()
	for thing: Array in CLUTTER:
		var def := PartLibrary.find(thing[0])
		var model: Node3D = def.look.build(def.size, def.color, def.finish)
		var holder := Node3D.new()
		holder.add_child(model)
		holder.position = _on_grass(thing[1])
		holder.rotation = thing[2]
		add_child(holder)


func _add_bench() -> void:
	var bench := Node3D.new()
	bench.add_child(Meshes.box(Vector3(0.7, 0.08, 2.2), WOOD, Vector3(0, 0.86, 0), "wood"))
	for x in [-0.28, 0.28]:
		for z in [-0.95, 0.95]:
			bench.add_child(Meshes.box(Vector3(0.09, 0.82, 0.09), WOOD.darkened(0.25), Vector3(x, 0.41, z), "wood"))
	bench.add_child(Meshes.box(Vector3(0.24, 0.16, 0.5), Color("9c2f24"), Vector3(0.05, 0.98, -0.6), "paint"))
	bench.add_child(Meshes.cylinder(0.02, 0.3, WOOD, Vector3(0, 0.92, 0.3), -1.0, "wood"))
	bench.position = _on_grass(Vector3(4.9, 0, 3.4))
	add_child(bench)


## The ground isn't quite flat.
func _on_grass(spot: Vector3) -> Vector3:
	var middle := Hill.height(Workshop.PLACE.x, Workshop.PLACE.y)
	return spot + Vector3.UP * (Hill.height(Workshop.PLACE.x + spot.x, Workshop.PLACE.y + spot.z) - middle)
