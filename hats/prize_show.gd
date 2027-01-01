class_name PrizeShow
extends Node3D
## Floats a prize in front of the booth for a while, turning around, with some sparkles.

const SHOW_TIME := 6.0
const GROW_TIME := 0.5
const TURN := 1.6
## How big things should look, in metres.
const SIZE := 0.42

var _thing: Node3D
var _age := 0.0


func clear() -> void:
	if _thing:
		_thing.queue_free()
	_thing = null


func present(prize: Prize) -> void:
	clear()
	_age = 0.0
	_thing = Node3D.new()
	var model := Vanity.build(prize.item) if prize.item else _heap(prize.amount.keys()[0])
	_thing.add_child(model)
	add_child(_thing)
	_center(model)
	_thing.scale = Vector3.ONE * 0.01
	add_child(Burst.new(Vector3.ZERO, _color_of(prize), 24, 2.5, 0.03))


func _color_of(prize: Prize) -> Color:
	if prize.item:
		return Vanity.RARITY_COLORS[Vanity.rarity(prize.item)]
	return Materials.COLORS[prize.amount.keys()[0]]


## A few pieces of a material, thrown on a heap.
func _heap(kind: String) -> Node3D:
	var heap := Node3D.new()
	for i in 5:
		var icon := ScrapLooks.piece_of(kind, i)
		icon.position = Vector3(0.12 * cos(i * 2.4), 0.05 * i, 0.12 * sin(i * 2.4))
		icon.rotation = Vector3(i * 0.7, i * 1.9, 0)
		heap.add_child(icon)
	return heap


## Puts its middle here, at the right size.
func _center(model: Node3D) -> void:
	var around := AABB()
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var box := global_transform.affine_inverse() * mesh.global_transform * mesh.get_aabb()
		around = around.merge(box) if around.size else box
	var fit := SIZE / maxf(around.size.length() * 0.62, 0.01)
	model.scale *= fit
	model.position = -around.get_center() * fit


func _process(delta: float) -> void:
	if not _thing:
		return
	_age += delta
	_thing.rotation.y += delta * TURN
	_thing.position.y = 0.03 * sin(_age * 2.0)
	var size := smoothstep(0.0, GROW_TIME, _age) - smoothstep(SHOW_TIME - GROW_TIME, SHOW_TIME, _age)
	_thing.scale = Vector3.ONE * maxf(size, 0.01)
	if _age > SHOW_TIME:
		clear()
