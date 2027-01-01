class_name MagicThings
## What a stage magician needs: a top hat, a wand, cards, a rabbit and a cape with a collar.

const SILK := Color("1b191f")
const BAND := Color("a51f2d")
const FUR := Color("f3eeea")
const PINK := Color("e79a9a")


## `at` is the middle of the brim.
static func top_hat(at: Vector3) -> Node3D:
	var hat := VanityLook.group([
		PartLook.blob(Vector3(0.33, 0.016, 0.35), SILK, Vector3.ZERO, "plain"),
		Meshes.cylinder(0.106, 0.19, SILK, Vector3(0, 0.095, 0), 0.122, "plain"),
		Meshes.cylinder(0.109, 0.036, BAND, Vector3(0, 0.026, 0), 0.111, "ceramic"),
		Meshes.cylinder(0.123, 0.006, SILK.lightened(0.12), Vector3(0, 0.191, 0), -1.0, "plain")])
	hat.position = at
	return hat


## Stands on its head, so you look into it. The brim is at `at`.
static func open_hat(at: Vector3) -> Node3D:
	var hat := top_hat(at)
	hat.rotation.x = PI
	hat.add_child(Meshes.cylinder(0.103, 0.004, Color("050506"), Vector3(0, -0.008, 0)))
	hat.add_child(Meshes.ring(0.113, 0.01, BAND, Vector3(0, -0.008, 0)))
	return hat


## Held in a hand, so it points away from the fingers and up. Its end is a node called Tip.
static func wand() -> Node3D:
	var stick := Node3D.new()
	stick.add_child(Meshes.cylinder(0.008, 0.26, SILK, Vector3(0, 0.05, 0), -1.0, "ceramic"))
	stick.add_child(Meshes.cylinder(0.0085, 0.035, FUR, Vector3(0, -0.08, 0), -1.0, "ceramic"))
	var tip := VanityLook.glowing(Meshes.cylinder(0.0088, 0.045, Color("fff3c4"), Vector3(0, 0.185, 0), -1.0, "ceramic"))
	tip.name = "Tip"
	stick.add_child(tip)
	stick.position = Vector3(0, -0.02, -0.09)
	stick.rotation = Vector3(-0.5, 0, 0.3)
	return stick


## Five cards, spread out.
static func cards() -> Node3D:
	var fan := Node3D.new()
	for i in 5:
		var card := Node3D.new()
		card.rotation.z = (i - 2) * -0.27
		card.position = Vector3(0, 0, i * 0.0025)
		card.add_child(Meshes.box(Vector3(0.062, 0.092, 0.0015), FUR, Vector3(0, 0.08, 0), "ceramic", 0.0006))
		var suit := VanityLook.heart(0.016) if i % 2 == 0 else VanityLook.star(4, 0.019, 0.009)
		card.add_child(VanityLook.plate(suit, 0.002, BAND if i % 2 == 0 else SILK, Vector3(0, 0.083, -0.0016)))
		fan.add_child(card)
	fan.position = Vector3(0, -0.02, -0.08)
	fan.rotation.x = -0.95
	return fan


## Only what comes out of the hat.
static func rabbit() -> Node3D:
	var things: Array = [
		PartLook.blob(Vector3(0.12, 0.16, 0.11), FUR, Vector3(0, 0.0, 0), "plain"),
		PartLook.blob(Vector3(0.1, 0.09, 0.1), FUR, Vector3(0, 0.1, -0.008), "plain"),
		PartLook.blob(Vector3(0.05, 0.035, 0.03), FUR, Vector3(0, 0.086, -0.052), "plain"),
		PartLook.blob(Vector3(0.014, 0.01, 0.01), PINK, Vector3(0, 0.098, -0.067), "ceramic")]
	for side: float in [-1.0, 1.0]:
		things.append(Meshes.ball(0.0085, SILK, Vector3(side * 0.029, 0.115, -0.046), "ceramic"))
		for part: Array in [[Vector3(0.032, 0.13, 0.016), FUR, 0.0], [Vector3(0.018, 0.1, 0.01), PINK, -0.005]]:
			var ear := PartLook.blob(part[0], part[1], Vector3(side * 0.032, 0.195, 0.005 + part[2]), "plain")
			things.append(VanityLook.turned(ear, Vector3(0, 0, side * -0.17)))
		things.append(PartLook.blob(Vector3(0.03, 0.03, 0.04), FUR, Vector3(side * 0.045, 0.03, -0.055), "plain"))
	return VanityLook.group(things)


## Hangs behind the shoulders, with a collar that stands up around the neck.
static func add_cape(to: Node3D, outside: Color, lining: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var drape := PackedVector2Array([Vector2(0, 0.16), Vector2(side * 0.15, 0.13), Vector2(side * 0.3, -0.4),
			Vector2(0, -0.4)])
		var collar := PackedVector2Array([Vector2(side * 0.01, 0.0), Vector2(side * 0.17, -0.01),
			Vector2(side * 0.215, 0.19), Vector2(side * 0.09, 0.11), Vector2(side * 0.01, 0.1)])
		for layer: Array in [[outside, 0.014], [lining, 0.0]]:
			to.add_child(VanityLook.plate(drape, 0.012, layer[0], Vector3(0, 0.27, 0.125 + layer[1]), "plain"))
			var flap := VanityLook.plate(collar, 0.01, layer[0], Vector3(0, 0.41, 0.09 + layer[1]), "ceramic")
			to.add_child(VanityLook.turned(flap, Vector3(0.05, side * 0.55, 0)))
