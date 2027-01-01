class_name WorkshopScenery
extends Node3D
## The stand that holds the cart up, and some things lying around.

const STEEL := Color("5d6468")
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
	for thing: Array in CLUTTER:
		var def := PartLibrary.find(thing[0])
		var model: Node3D = def.look.build(def.size, def.color, def.finish)
		var holder := Node3D.new()
		holder.add_child(model)
		holder.add_child(_solid(def.size))
		holder.position = _on_grass(thing[1])
		holder.rotation = thing[2]
		add_child(holder)


## So that nobody walks through it, and the ladder doesn't roll through it.
func _solid(size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = Layers.WALKERS
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	return body


## The ground isn't quite flat.
func _on_grass(spot: Vector3) -> Vector3:
	var middle := Hill.height(0, Workshop.place_z())
	return spot + Vector3.UP * (Hill.height(spot.x, Workshop.place_z() + spot.z) - middle)
