extends PartLook
## The curved blade of a snowplow truck, with a frame behind it and a flag on each end. Points along -Z.

const STEEL := Color("4f5356")
const STRIPE := Color("1f1d20")
const FLAG := Color("e0502a")
const SLICES := 7
const THICK := 0.045
const STRIPES := 6


static func build(size: Vector3, color: Color, finish: String) -> Node3D:
	var root := Node3D.new()
	# The blade is part of a circle, hollow in front.
	var deep := size.z * 0.42
	for i in SLICES:
		var low := _on_blade(float(i) / SLICES, size, deep)
		var high := _on_blade((i + 1.0) / SLICES, size, deep)
		var tall := low.distance_to(high) + THICK * 0.5
		var slice := Meshes.box(Vector3(size.x, tall, THICK), color, (low + high) / 2.0, finish)
		slice.rotation.x = atan2(high.z - low.z, high.y - low.y)
		root.add_child(slice)
	var edge := _on_blade(0.0, size, deep)
	for i in STRIPES:
		var wide := size.x / STRIPES
		root.add_child(Meshes.box(Vector3(wide, 0.09, THICK * 1.4), STRIPE if i % 2 else Color.WHITE,
			Vector3((i - (STRIPES - 1) / 2.0) * wide, edge.y + 0.045, edge.z), "metal"))
	var back := size.z / 2.0
	root.add_child(Meshes.box(Vector3(size.x * 0.6, 0.12, 0.08), STEEL, Vector3(0, 0, back - 0.05), "metal"))
	for side: float in [-1.0, 1.0]:
		for from: float in [0.15, 0.85]:
			var spot := _on_blade(from, size, deep)
			var to := Vector3(side * size.x * 0.24, 0, back - 0.05)
			root.add_child(bar(Vector3(side * size.x * 0.38, spot.y, spot.z + 0.02), to, 0.035, STEEL, "metal"))
		var top := _on_blade(1.0, size, deep) + Vector3(side * (size.x / 2.0 - 0.05), 0, 0)
		root.add_child(bar(top, top + Vector3.UP * 0.32, 0.012, STEEL, "metal"))
		root.add_child(Meshes.box(Vector3(0.15, 0.1, 0.01), FLAG, top + Vector3(-side * 0.075, 0.27, 0), "fabric", 0.002))
	return root


## A spot on the blade, from its lower edge at 0 to its upper edge at 1.
static func _on_blade(share: float, size: Vector3, deep: float) -> Vector3:
	var bend := 4.0 * share * (1.0 - share)
	return Vector3(0, (share - 0.5) * size.y, -size.z / 2.0 + 0.05 + deep * bend)
