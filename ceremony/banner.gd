class_name Banner
extends Node3D
## A banner between two poles behind the podium, with balloons.

const TALL := 4.3
const BEHIND := 1.9
const CLOTH := Color("7d1fa0")
const PAINT := Color("ffcf4a")
const SQUARES := 0.17
const COLORS: Array[Color] = [Color("e3323a"), Color("f7c531"), Color("2f8fe0"), Color("38b35c"), Color("ef6ab0")]


func _init(wide: float) -> void:
	position.z = BEHIND
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * wide / 2.0, 0, 0)
		add_child(Meshes.cylinder(0.06, TALL + 0.6, Color("f1ece0"), at + Vector3(0, TALL / 2.0, 0), -1.0, "paint"))
		add_child(Meshes.ball(0.11, PAINT, at + Vector3(0, TALL + 0.33, 0), "gold"))
		_add_balloons(at + Vector3(side * 0.1, TALL - 1.5, -0.1))
	add_child(Meshes.box(Vector3(wide, 1.0, 0.05), CLOTH, Vector3(0, TALL - 0.55, 0), "fabric", 0.01))
	_add_flags(wide)
	var words := Label3D.new()
	words.text = "CHAMPIONS!"
	words.font = SignLook.title_font()
	words.font_size = 200
	words.pixel_size = 0.0038
	words.modulate = PAINT
	words.outline_modulate = Color("3a0d4c")
	words.outline_size = 30
	words.position = Vector3(0, TALL - 0.55, -0.04)
	words.rotation.y = PI
	add_child(words)


## Black and white squares along both edges, like the flag at a finish.
func _add_flags(wide: float) -> void:
	for color: Color in [Color("1f1d20"), Color("f1ece0")]:
		var spots := []
		for row in 4:
			for i in int(wide / SQUARES):
				if (i + row) % 2 == int(color.r > 0.5):
					var y := TALL - 0.05 - (row % 2) * SQUARES - (1.0 if row > 1 else 0.0)
					spots.append(Transform3D(Basis.IDENTITY, Vector3((i + 0.5) * SQUARES - wide / 2.0, y, -0.005)))
		var square := BoxMesh.new()
		square.size = Vector3(SQUARES, SQUARES, 0.06)
		square.material = Finishes.make("fabric", color)
		add_child(Scatter.make(square, spots))


func _add_balloons(at: Vector3) -> void:
	for i in 7:
		var out := Vector3(sin(i * 2.4) * 0.3, (i % 4) * 0.24, cos(i * 2.4) * 0.25)
		add_child(PartLook.bar(at - Vector3(0, 0.7, 0), at + out, 0.006, Color("f1ece0")))
		add_child(PartLook.blob(Vector3(0.38, 0.46, 0.38), COLORS[i % COLORS.size()], at + out, "ceramic"))
