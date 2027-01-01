class_name ScrapLooks
## Models for small loose scrap. Each returns {model, size, title, material}.

const WOOD := Color("b58a58")
const STEEL := Color("a9adb0")
const BONE := Color("e6dec8")
const COPPER := Color("b8693a")
const BLACK := Color("2a2a2c")
const MONEY := Color("6fae72")

## How often a piece is cash. A fresh rival drops about 35 pieces in a hard crash.
const CASH_CHANCE := 0.07


## The same number always gives the same piece. `electrical` is the share of the materials that
## is electrical. The rest is half wood and half metal.
static func pick(number: int, electrical: float) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = number
	if rng.randf() < CASH_CHANCE:
		return cash()
	var makers: Array[Callable] = [_plank, _plank, _pipe, _gear]
	if rng.randf() < electrical:
		makers = [_battery, _coil]
	return makers[rng.randi() % makers.size()].call(rng)


## A model of one piece of this material. Bones never lie around loose, but they are here too.
static func piece_of(material: String, number: int) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = number
	match material:
		"cash":
			return cash().model
		"wood":
			return _plank(rng).model
		"metal":
			return [_pipe, _gear][number % 2].call(rng).model
		"electrical":
			return [_battery, _coil][number % 2].call(rng).model
	return BoneEnd.make(0.13)


static func cash() -> Dictionary:
	var size := Vector3(0.3, 0.08, 0.15)
	var wad := Meshes.box(size, MONEY, Vector3.ZERO, "plain", 0.006)
	wad.add_child(Meshes.box(Vector3(0.07, 0.086, 0.156), BONE, Vector3.ZERO, "plain", 0.004))
	return {model = wad, size = size, title = "wad of cash", material = "cash"}


static func _plank(rng: RandomNumberGenerator) -> Dictionary:
	var size := Vector3(rng.randf_range(0.3, 0.55), 0.03, 0.1)
	var plank := Meshes.box(size, WOOD.darkened(rng.randf() * 0.3), Vector3.ZERO, "wood", 0.006)
	return {model = plank, size = size, title = "plank", material = "wood"}


static func _pipe(rng: RandomNumberGenerator) -> Dictionary:
	var length := rng.randf_range(0.25, 0.5)
	var pipe := Meshes.cylinder(0.025, length, STEEL, Vector3.ZERO, -1.0, "metal")
	pipe.add_child(Meshes.cylinder(0.035, 0.05, STEEL.darkened(0.3), Vector3.UP * length * 0.45, -1.0, "metal"))
	return {model = pipe, size = Vector3(0.06, length, 0.06), title = "pipe", material = "metal"}


static func _gear(_rng: RandomNumberGenerator) -> Dictionary:
	var gear := Meshes.cylinder(0.09, 0.035, STEEL.darkened(0.15), Vector3.ZERO, -1.0, "metal")
	for i in 4:
		var teeth := Meshes.box(Vector3(0.23, 0.034, 0.035), STEEL.darkened(0.15), Vector3.ZERO, "metal", 0.004)
		teeth.rotation.y = PI * i / 4.0
		gear.add_child(teeth)
	return {model = gear, size = Vector3(0.21, 0.04, 0.21), title = "gear", material = "metal"}


static func _battery(_rng: RandomNumberGenerator) -> Dictionary:
	var size := Vector3(0.2, 0.15, 0.13)
	var box := Meshes.box(size, BLACK, Vector3.ZERO, "plain")
	for x in [-0.06, 0.06]:
		box.add_child(Meshes.cylinder(0.013, 0.03, COPPER, Vector3(x, 0.085, 0), -1.0, "gold"))
	return {model = box, size = size, title = "battery", material = "electrical"}


static func _coil(_rng: RandomNumberGenerator) -> Dictionary:
	var coil := Node3D.new()
	for y in [-0.02, 0.0, 0.02]:
		coil.add_child(Meshes.ring(0.11, 0.022, COPPER, Vector3(0, y, 0), "gold"))
	return {model = coil, size = Vector3(0.2, 0.06, 0.2), title = "coil of wire", material = "electrical"}
