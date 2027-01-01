class_name WheelSpot
## Where a wheel goes when you point at a part: always with its hub against the side, never with its
## tread, unless there is no side close by.

## A surface counts as a side when the axle points into it at least this much (1 is straight).
const SIDE := 0.6
## How far below the edge the hub sits when you point at the top of something thick, in metres.
const BELOW_EDGE := 0.12


## The middle of the wheel, or Vector3.INF when it can only stand on its tread, like in the middle
## of the floor. `basis` is how the wheel is turned, and `normal` points away from the surface.
static func hub(def: PartDef, basis: Basis, hit: Vector3, normal: Vector3, onto: PlannedPart) -> Vector3:
	var axle := basis.x
	var facing := axle.dot(normal)
	if absf(facing) >= SIDE:
		return hit + axle * signf(facing) * _reach(def)
	# Away from the middle of the cart, so wheels end up on the outside.
	var out := axle if axle.dot(hit) >= 0.0 else -axle
	var along := out.slide(normal).normalized()
	var distance := _to_side(along, hit, onto)
	if distance > def.size.y / 2.0:
		return Vector3.INF
	var thick := onto.def().size.dot((onto.place().basis.inverse() * normal).abs())
	return hit + along * distance - normal * minf(BELOW_EDGE, thick / 2.0) + out * _reach(def)


static func _reach(def: PartDef) -> float:
	return def.size.x / 2.0 - Placement.SINK


## How far it is from a spot on a part to the side that lies this way.
static func _to_side(way: Vector3, hit: Vector3, onto: PlannedPart) -> float:
	var local := onto.place().basis.inverse() * way
	var spot := onto.place().affine_inverse() * hit
	var axis := local.abs().max_axis_index()
	return (onto.def().size[axis] / 2.0 - spot[axis] * signf(local[axis])) / absf(local[axis])
