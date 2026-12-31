class_name SeatBelt
extends Node3D
## The strap across someone in a car seat. It is part of the person, in their own size.

const COLOR := Color("a3231c")
const WIDE := 0.045
const THICK := 0.012
## Somewhere inside the body.
const INSIDE := Vector3(0, -0.1, 0.0)
## Each strap goes over these spots, measured from the middle of a full-grown person.
const STRAPS := [
	[Vector3(0.12, 0.1, 0.12), Vector3(0.12, 0.19, -0.04), Vector3(0.1, 0.12, -0.2), Vector3(0.03, -0.04, -0.27),
		Vector3(-0.08, -0.22, -0.28), Vector3(-0.17, -0.33, -0.22), Vector3(-0.23, -0.4, 0.0)],
	[Vector3(0.23, -0.4, 0.0), Vector3(0.18, -0.31, -0.2), Vector3(0.0, -0.28, -0.29), Vector3(-0.12, -0.3, -0.26)],
]


func _init(body_scale: float) -> void:
	scale = Vector3.ONE * body_scale
	for strap: Array in STRAPS:
		for i in strap.size() - 1:
			add_child(_piece(strap[i], strap[i + 1]))
	add_child(Meshes.box(Vector3(0.06, 0.05, 0.02), Color("b9bcc0"), STRAPS[1][3] + Vector3(0, 0, -0.012), "metal"))


func _piece(from: Vector3, to: Vector3) -> Node3D:
	var long := from.distance_to(to) + WIDE * 0.3
	var middle := (from + to) / 2.0
	var piece := Meshes.box(Vector3(WIDE, THICK, long), COLOR, middle, "fabric", 0.004)
	# Its flat side faces away from the body.
	piece.basis = Basis.looking_at(to - from, middle - INSIDE)
	return piece
