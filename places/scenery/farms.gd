extends Node3D
## Red barns with silos, standing in the fields.

const RED := Color("9c2f26")
const WHITE := Color("e9e4d8")
const ROOF := Color("4d4a48")
## Side of the road, and how far along the hill as a share of its length.
const SPOTS := [Vector2(-46, 0.12), Vector2(44, -0.2), Vector2(-50, -0.62), Vector2(48, 0.66), Vector2(56, 0.2)]


func _init(ground: Ground) -> void:
	var barn := Bake.mesh(_make_barn())
	var places := []
	for spot: Vector2 in SPOTS:
		var at := ground.on_ground(spot.x, spot.y * ground.level.length) + Vector3.DOWN * 1.2
		places.append(Transform3D(Basis(Vector3.UP, PI / 2.0 * -signf(spot.x) + 0.3 * sin(at.z)), at))
	add_child(Scatter.make(barn, places))


func _make_barn() -> Node3D:
	var barn := Node3D.new()
	barn.add_child(Meshes.box(Vector3(9, 6.4, 13), RED, Vector3(0, 3.2, 0), "wood"))
	for side: float in [-1.0, 1.0]:
		# A steep piece of roof, and a flatter one above it.
		for slant: Array in [[4.1, 7.3, 1.05, 3.0], [1.75, 9.0, 0.42, 3.9]]:
			var roof := Meshes.box(Vector3(slant[3], 0.2, 13.8), ROOF, Vector3(side * slant[0], slant[1], 0), "metal")
			roof.rotation.z = -side * slant[2]
			barn.add_child(roof)
	barn.add_child(Meshes.box(Vector3(6.2, 3.0, 12.9), RED, Vector3(0, 7.4, 0), "wood"))
	barn.add_child(Meshes.box(Vector3(3.6, 4.0, 0.1), WHITE, Vector3(0, 2.6, -6.55), "wood"))
	barn.add_child(Meshes.box(Vector3(3.2, 3.6, 0.16), RED.darkened(0.2), Vector3(0, 2.6, -6.55), "wood"))
	for tilt: float in [-0.84, 0.84]:
		var brace := Meshes.box(Vector3(0.22, 4.8, 0.2), WHITE, Vector3(0, 2.6, -6.57), "wood")
		brace.rotation.z = tilt
		barn.add_child(brace)
	barn.add_child(Meshes.box(Vector3(1.4, 1.4, 0.2), WHITE, Vector3(0, 7.3, -6.5), "wood"))
	barn.add_child(Meshes.cylinder(2.1, 11.0, WHITE.darkened(0.2), Vector3(8.0, 5.5, 2.0), -1.0, "metal"))
	barn.add_child(Meshes.ball(2.1, ROOF, Vector3(8.0, 11.0, 2.0), "metal"))
	return barn
