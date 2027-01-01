class_name ShopStand
extends Node3D
## The shopkeeper and his stand, on the hilltop next to your cart. Other shops start from this one
## and change the words, the colors, who sells there and what is on the counter.

const WOOD := Color("9a6f42")
const CLOTH := [Color("b8382e"), Color("efe6d2")]
const STRIPES := 8
const WIDE := 2.6
## How close you have to be, in metres.
const REACH := 3.3
## Things for sale on the counter: name, place, turn.
const WARES := [
	["spike", Vector3(-0.85, 1.05, 0), Vector3(0, 0.6, 0)], ["lid", Vector3(0.95, 1.4, -0.05), Vector3(-0.25, 0.3, 0)],
	["little_wheel", Vector3(0.45, 1.13, 0.1), Vector3(0, 0.9, 0)],
]

var _keeper: PersonModel
var _pose := WalkPose.new()
var _age := 0.0


func _init(title := "SCRAP SHOP", keeper := "shopkeeper", cloth := CLOTH) -> void:
	_add_counter()
	_add_roof(cloth)
	_add_wares()
	_keeper = PersonModel.new(keeper, 0.98)
	_keeper.position = Vector3(-0.15, 0.14, 0.75)
	add_child(_keeper)
	var sign_words := Label3D.new()
	sign_words.text = title
	sign_words.font_size = 72
	sign_words.pixel_size = 0.0042
	sign_words.outline_size = 16
	sign_words.position = Vector3(0, 2.78, -0.62)
	sign_words.rotation.y = PI
	add_child(sign_words)


func is_close(to: Vector3) -> bool:
	return global_position.distance_to(to) < REACH


func is_looked_at(camera: Camera3D) -> bool:
	var to := to_global(Vector3(0, 1.3, 0.3)) - camera.global_position
	return is_close(camera.global_position) and to.normalized().dot(-camera.global_basis.z) > 0.8


## He sways a little while he waits.
func _process(delta: float) -> void:
	_age += delta
	_pose.step = _age * 1.6
	_pose.effort = 0.06
	_keeper.pose(_pose.places(BodyPlan.make(0.98)))


func _add_wares() -> void:
	for ware: Array in WARES:
		var def := PartLibrary.find(ware[0])
		var model: Node3D = def.look.build(def.size, def.color, def.finish)
		model.position += ware[1]
		model.rotation += ware[2]
		add_child(model)


func _add_counter() -> void:
	add_child(Meshes.box(Vector3(WIDE, 0.08, 0.7), WOOD, Vector3(0, 0.98, 0), "wood"))
	for i in 5:
		var board := Vector3(WIDE, 0.17, 0.05)
		add_child(Meshes.box(board, WOOD.darkened(0.1 + 0.06 * (i % 2)), Vector3(0, 0.12 + i * 0.19, -0.3), "wood"))
	var solid := StaticBody3D.new()
	solid.collision_layer = Layers.WALKERS
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(WIDE, 2.0, 0.7)
	shape.position.y = 1.0
	solid.add_child(shape)
	add_child(solid)


func _add_roof(cloth: Array) -> void:
	for x in [-0.5, 0.5]:
		for z in [-0.35, 1.2]:
			add_child(Meshes.box(Vector3(0.09, 2.4, 0.09), WOOD.darkened(0.25), Vector3(x * WIDE, 1.2, z), "wood"))
	var stripe := (WIDE + 0.4) / STRIPES
	for i in STRIPES:
		var size := Vector3(stripe, 0.05, 2.2)
		var strip := Meshes.box(size, cloth[i % 2], Vector3((i + 0.5) * stripe - WIDE / 2.0 - 0.2, 2.42, 0.4), "fabric")
		strip.rotation.x = 0.12
		add_child(strip)
