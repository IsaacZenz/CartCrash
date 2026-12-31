class_name SteeringColumn
## The slanted post that every steering wheel is on, with a bar back to the seat it belongs to.

const IRON := Color("56585a")
## How far the top leans towards the driver, in radians.
const TILT := 0.9


## Returns the whole model. `rim` is what the driver holds, lying flat, and is put on top.
static func make(size: Vector3, rim: Node3D) -> Node3D:
	var root := Node3D.new()
	var hub := Vector3(0, size.y / 2.0 - 0.18, 0.02)
	var foot := Vector3(0, -size.y / 2.0, -size.z * 0.4)
	root.add_child(_bar(foot, hub, 0.025))
	root.add_child(_bar(foot.lerp(hub, 0.15), Vector3(0, foot.y + 0.12, size.z / 2.0 + 0.1), 0.018))
	root.add_child(Meshes.cylinder(0.07, 0.025, IRON.darkened(0.3), foot + Vector3.UP * 0.0125, -1.0, "metal"))
	rim.position = hub
	rim.rotation.x = TILT
	root.add_child(rim)
	return root


static func _bar(from: Vector3, to: Vector3, radius: float) -> Node3D:
	var bar := Meshes.cylinder(radius, from.distance_to(to), IRON, (from + to) / 2.0, -1.0, "metal")
	bar.rotation.x = atan2(to.z - from.z, to.y - from.y)
	return bar
