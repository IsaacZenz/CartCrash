class_name Container3D
extends Node3D
## A small crate, sack or keg with a strap over it.

const KINDS := 3
const WOOD := Color("b98f5c")
const CLOTH := Color("b39a6e")
const STEEL := Color("7b5b3a")
const STRAP := Color("3a3630")

## Index of the deck piece it stands on.
var deck: int
## Color of the puff when it bursts.
var dust := WOOD


func _init(kind: int, deck_index: int) -> void:
	deck = deck_index
	match kind:
		0:
			_make_crate()
		1:
			_make_sack()
		_:
			_make_keg()


func _make_crate() -> void:
	var look: Node3D = load("res://parts/looks/crate.gd").build(Vector3.ONE * 0.38, WOOD, "wood")
	look.position.y = 0.19
	add_child(look)
	add_child(Meshes.box(Vector3(0.06, 0.395, 0.395), STRAP, Vector3(0, 0.19, 0), "fabric"))


func _make_sack() -> void:
	dust = CLOTH
	var body := Meshes.ball(0.21, CLOTH, Vector3(0, 0.17, 0), "fabric")
	body.scale = Vector3(1.0, 0.92, 0.9)
	add_child(body)
	add_child(Meshes.cylinder(0.05, 0.1, CLOTH.darkened(0.1), Vector3(0, 0.38, 0), 0.1, "fabric"))
	add_child(Meshes.ring(0.065, 0.02, STRAP, Vector3(0, 0.35, 0), "fabric"))


func _make_keg() -> void:
	dust = STEEL
	var body := Meshes.ball(0.215, STEEL, Vector3(0, 0.2, 0), "wood")
	body.scale.y = 1.15
	add_child(body)
	add_child(Meshes.cylinder(0.165, 0.4, STEEL.darkened(0.1), Vector3(0, 0.2, 0), -1.0, "wood"))
	for y in [0.1, 0.3]:
		add_child(Meshes.ring(0.215, 0.03, STRAP, Vector3(0, y, 0), "metal"))
