class_name Patches
## Spots on the road that are slippery or slow. Where they are follows from the level, so every
## run on a hill and every computer has the same ones. CartWheels asks about each wheel.

## grip: how much of a wheel's grip is left. drag: how hard it slows a cart, 0 not at all.
## size: half the width and half the length, in metres.
const KINDS := {
	"ice": {grip = 0.3, drag = 0.0, size = Vector2(3.2, 6.0), color = Color("8fb9d2", 0.8), shine = 0.95},
	"sand": {grip = 0.6, drag = 0.25, size = Vector2(3.4, 4.0), color = Color("e8c98f"), shine = 0.0},
	"mud": {grip = 0.5, drag = 0.2, size = Vector2(3.0, 4.5), color = Color("3f2d1c"), shine = 0.75},
	"slick": {grip = 0.35, drag = 0.0, size = Vector2(3.0, 5.0), color = Color("1f7a4d", 0.7), shine = 0.95},
}

## Both slopes are for people, in a versus match. Then they are the same, and count on both.
static var are_mirrored := false
## Each is {kind, at: Vector2, half: Vector2}.
static var all: Array[Dictionary] = []


static func lay(level: Level, is_mirrored := false) -> void:
	are_mirrored = is_mirrored
	all.clear()
	var wanted: Array[String] = []
	for kind: String in level.place.patches:
		for i in level.place.patches[kind]:
			wanted.append(kind)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("patches %d" % level.number)
	for side: float in [1.0, -1.0]:
		if is_mirrored:
			rng.seed = hash("patches %d" % level.number)
		for i in wanted.size():
			var share := (i + rng.randf_range(0.2, 0.8)) / wanted.size()
			var z := side * lerpf(Course.LAST - 8.0, level.length - 26.0, share)
			var kind: Dictionary = KINDS[wanted[i]]
			var aside := rng.randf_range(-3.5, 3.5) * (side if is_mirrored else 1.0)
			all.append({
				kind = kind, at = Vector2(Hill.road_x(z) + aside, z),
				half = kind.size * rng.randf_range(0.8, 1.2)})


## The kind of ground here, or an empty dictionary for plain road. On the rival's side patches are
## only there to look at.
static func under(at: Vector3) -> Dictionary:
	if at.z < 0.0 and not are_mirrored:
		return {}
	for patch in all:
		var gap: Vector2 = (Vector2(at.x, at.z) - patch.at) / patch.half
		if gap.length_squared() < 1.0:
			return patch.kind
	return {}
