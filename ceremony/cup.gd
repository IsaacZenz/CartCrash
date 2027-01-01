class_name Cup
extends Node3D
## A gold cup taller than you, with a tiny cart on top.

const GOLD := Color("dba728")
const STONE := Color("3b2a1d")
## The outline of the cup, from the bottom up: how wide and how high.
const SHAPE: Array[Vector2] = [Vector2(0.42, 0.5), Vector2(0.12, 0.72), Vector2(0.09, 0.95), Vector2(0.3, 1.1),
	Vector2(0.55, 1.45), Vector2(0.62, 1.95)]


func _init() -> void:
	add_child(Meshes.box(Vector3(1.3, 0.5, 1.3), STONE, Vector3(0, 0.22, 0), "wood"))
	for i in SHAPE.size() - 1:
		var low := SHAPE[i]
		var high := SHAPE[i + 1]
		add_child(Meshes.cylinder(low.x, high.y - low.y, GOLD, Vector3(0, (low.y + high.y) / 2.0, 0), high.x, "gold"))
	add_child(Meshes.ring(0.66, 0.08, GOLD, Vector3(0, 1.95, 0), "gold"))
	for side: float in [-1.0, 1.0]:
		var handle := Meshes.ring(0.3, 0.07, GOLD, Vector3(side * 0.68, 1.6, 0), "gold")
		handle.rotation.x = PI / 2.0
		add_child(handle)
	var cart := Vanity.build("tiny_cart")
	cart.position.y = 1.75
	cart.scale = Vector3.ONE * 3.0
	cart.rotation.y = 0.9
	add_child(cart)
