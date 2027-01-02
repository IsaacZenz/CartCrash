class_name Ground
extends RefCounted
## The shape of the ground of one run, in plain sums: two slopes facing each other across a valley floor. Z runs
## along the track. Hill is the same shape as something to stand on.

const FLOOR_END := 9.0
## Ground behind the top of the slope.
const BEHIND := 76.0
## How far behind the top the middle of the workshop is.
const WORKSHOP := 12.0
## Half the width of the road.
const TRACK := 8.0
## Past this distance from the track the banks level off into rolling hills.
const BANK := 13.0
const HILLS := 10.0
## Bends and humps start this far from the middle, so carts meet on a straight piece of road.
const STRAIGHT := 42.0
const EASE_IN := 24.0
## How quickly bends and humps follow each other, in radians per metre.
const BENDS := 0.05
const HUMPS := 0.23

var level: Level
## In a versus match both sides get exactly the same slope, down to every bump. Otherwise the little bumps
## are different on each side.
var is_mirrored: bool


func _init(of: Level, mirrored: bool) -> void:
	level = of
	is_mirrored = mirrored


## Where a cart starts.
func start_z() -> float:
	return level.length - 10.0


## The middle of the workshop, and of the party after you win.
func workshop_z() -> float:
	return level.length + WORKSHOP


## Puts something that is measured from the middle of the workshop on the ground there, which isn't quite flat.
func in_workshop(spot: Vector3) -> Vector3:
	return spot + Vector3.UP * (height(spot.x, workshop_z() + spot.z) - height(0, workshop_z()))


## How far the ground goes.
func end() -> float:
	return level.length + BEHIND


## The middle of the road.
func road_x(z: float) -> float:
	return signf(z) * level.place.winding * sin((absf(z) - STRAIGHT) * BENDS) * _off_the_flat(z)


func height(x: float, z: float) -> float:
	var place := level.place
	var small := 1.0
	if is_mirrored:
		# Flat in the very middle, where the two sides meet.
		small = smoothstep(0.0, FLOOR_END, absf(z))
		if z < 0.0:
			x = -x
			z = -z
	var s := clampf((absf(z) - FLOOR_END) / (level.length - FLOOR_END), 0.0, 1.0)
	var along := place.top * s * s * (3.0 - 2.0 * s)
	if place.humps:
		along += place.humps * sin((absf(z) - STRAIGHT) * HUMPS) * _off_the_flat(z)
	if place.winding:
		x -= road_x(z)
	var out := maxf(absf(x) - TRACK, 0.0)
	var bank := minf(out, BANK)
	var beyond := out - bank
	var rolling := 2.0 * BANK * place.bank * HILLS * (1.0 - exp(-beyond / HILLS))
	rolling += place.rolling * 0.12 * beyond * sin(z * 0.045 + signf(x)) * minf(beyond / 20.0, 1.0) * small
	var bumps := 0.07 * sin(z * 0.55 + x * 0.3) + 0.05 * sin(x * 0.9 - z * 0.2)
	return along + bank * bank * place.bank + rolling + bumps * small * minf(place.rolling, 1.0)


## 0 in the middle of the valley and at the top, where carts are built, and 1 on the way down.
func _off_the_flat(z: float) -> float:
	var from_top := level.length - 14.0 - absf(z)
	return smoothstep(0.0, EASE_IN, absf(z) - STRAIGHT) * smoothstep(0.0, EASE_IN, from_top)


## The angle to tilt something by so it sits flat on the slope.
func slope(x: float, z: float) -> float:
	return -atan2(height(x, z + 1.0) - height(x, z - 1.0), 2.0)


func on_ground(x: float, z: float) -> Vector3:
	return Vector3(x, height(x, z), z)


## Which way the ground faces.
func facing(x: float, z: float) -> Vector3:
	var across := Vector3(2.0, height(x + 1.0, z) - height(x - 1.0, z), 0.0)
	var along := Vector3(0.0, height(x, z + 1.0) - height(x, z - 1.0), 2.0)
	return along.cross(across).normalized()
