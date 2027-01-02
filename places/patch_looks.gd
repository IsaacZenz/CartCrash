class_name PatchLooks
extends Node3D
## Draws the slippery and slow spots, as thin sheets that follow the ground.

const RINGS := 6
const AROUND := 28
const LIFT := 0.035

var _ground: Ground


func _init(ground: Ground, patches: Patches) -> void:
	_ground = ground
	for i in patches.all.size():
		add_child(_make_sheet(patches.all[i], i))


func _make_sheet(patch: Dictionary, number: int) -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in RINGS + 1:
		for step in AROUND:
			var turn := TAU * step / AROUND
			# A wobbly edge, so it doesn't look stamped.
			var reach := (0.93 + 0.1 * sin(turn * 3.0 + number) + 0.05 * sin(turn * 7.0)) * ring / RINGS
			var at: Vector2 = patch.at + Vector2(cos(turn), sin(turn)) * patch.half * reach
			tool.set_color(Color(1, 1, 1, clampf((RINGS - ring) * 0.8, 0.0, 1.0)))
			tool.set_uv(at * 0.2)
			tool.add_vertex(_ground.on_ground(at.x, at.y) + Vector3.UP * LIFT)
	for ring in RINGS:
		for step in AROUND:
			var a := ring * AROUND + step
			var b := ring * AROUND + (step + 1) % AROUND
			for index in [a, a + AROUND, b, b, a + AROUND, b + AROUND]:
				tool.add_index(index)
	tool.generate_normals()
	var sheet := MeshInstance3D.new()
	sheet.mesh = tool.commit()
	sheet.material_override = _make_paint(patch.kind)
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return sheet


func _make_paint(kind: Dictionary) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = kind.color
	paint.vertex_color_use_as_albedo = true
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.roughness = 1.0 - kind.shine
	paint.metallic_specular = 0.3 + 0.6 * kind.shine
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	return paint
