class_name CargoLoad
extends Node3D
## Containers of loose scrap strapped to a cart. They are not part of its structure: they
## hold nothing together, stop nothing, and burst open in a crash.

signal burst(at: Vector3, color: Color)
## `number` is which container it was, counted from the first one loaded.
## `looks` is what open_number() was given.
signal opened(number: int, looks: Array[int], pieces: Array[LooseScrap])

## Places on the deck, and which deck piece is underneath (its index in the cart's parts).
const SPOTS := [
	[Vector3(-0.58, 0.11, 1.38), 2], [Vector3(0.58, 0.11, 1.38), 2],
	[Vector3(-0.58, 0.11, 0.92), 2], [Vector3(0.58, 0.11, 0.92), 2],
	[Vector3(-0.56, 0.11, 0.42), 0], [Vector3(0.56, 0.11, 0.42), 0],
	[Vector3(-0.56, 0.11, -0.9), 1], [Vector3(0.56, 0.11, -0.9), 1],
	[Vector3(-0.58, 0.51, 1.36), 2], [Vector3(0.58, 0.51, 1.36), 2],
]
const ROOM := 0.42
## A hit this hard (m/s) bursts everything. Softer ones burst fewer.
const FULL_BURST := 11.0
const PIECES_EACH := 5

## Off when another computer decides what bursts.
var decides := true
## The share of the scrap that is electrical.
var electrical := 0.0
## How many loose pieces have come out so far.
var spilled := 0

var _cart: Cart
var _containers: Array[Container3D] = []
var _loaded: Array[Container3D] = []


func _init(cart: Cart, count: int, random_seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed
	_cart = cart
	for spot: Array in SPOTS:
		if _containers.size() < count and _has_room(spot[0]):
			var container := Container3D.new(rng.randi() % Container3D.KINDS, spot[1])
			container.position = spot[0]
			container.rotation.y = rng.randf_range(-0.25, 0.25)
			add_child(container)
			_containers.append(container)
	_loaded = _containers.duplicate()
	cart.crashed.connect(_on_crashed)
	cart.add_child(self)


## Leaves out spots where something is bolted on.
func _has_room(at: Vector3) -> bool:
	return _cart.parts.slice(StarterCarts.BASE.size()).all(func(p: CartPart) -> bool:
		var gap := (p.at - at - Vector3.UP * 0.2).abs() - p.def.size / 2.0
		return maxf(gap.x, maxf(gap.y, gap.z)) > ROOM / 2.0 - 0.06)


## The harder the hit, the more of it comes loose.
func _on_crashed(_at: Vector3, strength: float) -> void:
	if not decides:
		return
	for i in ceili(_loaded.size() * clampf(strength / FULL_BURST, 0.0, 1.0)):
		if not _containers.is_empty():
			_open.call_deferred(_containers.pop_back(), strength)


func _physics_process(_delta: float) -> void:
	if not decides:
		return
	for container: Container3D in _containers.duplicate():
		if not _cart.parts[container.deck].attached:
			_containers.erase(container)
			_open(container, 4.0)


func _open(container: Container3D, violence: float) -> void:
	var looks: Array[int] = []
	for i in PIECES_EACH:
		looks.append(_cart.luck.randi())
	open_number(_loaded.find(container), looks, violence)


## What comes out goes along with the cart.
func _speed() -> Vector3:
	return _cart.linear_velocity


## `looks` has one number for each piece that comes out, and decides what it is.
func open_number(number: int, looks: Array[int], violence: float) -> void:
	var container := _loaded[number]
	var at := container.global_position + Vector3.UP * 0.25
	var pieces: Array[LooseScrap] = []
	for number_drawn in looks:
		var look := ScrapLooks.pick(number_drawn, electrical)
		var piece := LooseScrap.new(look, ScrapValue.of_piece(look.material))
		_cart.get_parent().add_child(piece)
		piece.fling(at, _speed(), violence, _cart.luck)
		pieces.append(piece)
	spilled += pieces.size()
	burst.emit(at, container.dust)
	opened.emit(number, looks, pieces)
	container.queue_free()
