class_name Placement
## Works out where a held part goes when you point at a spot on the cart. Everything here is
## measured from the middle of the deck.

## How far a part sinks into what it is stuck to, so no gap shows.
const SINK := 0.012
## Snapping rounds to this many metres.
const GRID := 0.1
## Corners this much further from the surface than the nearest one barely count, in metres.
const FOOT := 0.04


## `turn` is how the player has turned the part. `normal` points away from the surface.
static func work_out(
	def: PartDef, hit: Vector3, normal: Vector3, onto: PlannedPart, turn: Vector3, snapping: bool
) -> Transform3D:
	if snapping:
		hit = _snap(hit, normal, onto.place())
	var basis := resting(def, normal, onto, snapping) * Basis.from_euler(turn)
	if def.role == PartDef.Role.WHEEL:
		var hub := WheelSpot.hub(def, basis, hit, normal, onto)
		if hub.is_finite():
			return Transform3D(basis, hub)
	return Transform3D(basis, hit - _foot(basis, def.size / 2.0, normal) - normal * SINK)


## How a part sits before the player turns it. Attachments point away from the surface, and
## wheels, seats and boosters stay upright, facing the front. Building pieces line up with what
## they are stuck to.
static func resting(def: PartDef, normal: Vector3, onto: PlannedPart, snapping: bool) -> Basis:
	if def.points_out:
		var up := Vector3.FORWARD if absf(normal.y) > 0.9 else Vector3.UP
		return Basis.looking_at(normal, up)
	var stays_upright := def.role == PartDef.Role.WHEEL or def.is_seat or def.push > 0.0
	return Basis.from_euler(onto.tilt) if snapping and not stays_upright else Basis.IDENTITY


## Rounds the spot along the surface, counted from the middle of the part it is on.
static func _snap(hit: Vector3, normal: Vector3, onto: Transform3D) -> Vector3:
	var spot := onto.affine_inverse() * hit
	var rounded := spot.snapped(Vector3.ONE * GRID)
	var away := onto.basis.inverse() * normal
	rounded -= away * (rounded - spot).dot(away)
	return onto * rounded


## The middle of whatever side, edge or corner of the box touches the surface first. A
## tipped pole therefore stands on its end, and a flat plank lies on its face.
static func _foot(basis: Basis, half: Vector3, normal: Vector3) -> Vector3:
	var corners: Array[Vector3] = []
	var nearest := INF
	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			for z in [-1.0, 1.0]:
				corners.append(basis * (half * Vector3(x, y, z)))
				nearest = minf(nearest, corners[-1].dot(normal))
	var foot := Vector3.ZERO
	var total := 0.0
	for corner in corners:
		var weight := exp((nearest - corner.dot(normal)) / FOOT)
		foot += corner * weight
		total += weight
	foot /= total
	return foot + normal * (nearest - foot.dot(normal))
