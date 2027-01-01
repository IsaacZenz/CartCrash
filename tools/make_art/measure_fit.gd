extends SceneTree
## Measures where the eyes and the back of a person are, for hats/fit.gd:
## godot --headless -s tools/make_art/measure_fit.gd -- hank june

const BLADES := 0.31


func _init() -> void:
	for person in OS.get_cmdline_user_args():
		_measure(person)
	quit()


func _measure(person: String) -> void:
	var scene: Node = load("res://players/people/%s.glb" % person).instantiate()
	var model: MeshInstance3D = scene.find_children("*", "MeshInstance3D", true, false)[0]
	var eyes := _points(model.mesh, "eyes")
	var box := AABB(eyes[0], Vector3.ZERO)
	for point in eyes:
		box = box.expand(point)
	var between := Vector3(0, box.get_center().y, box.position.z)
	var chest := _bind(model.skin, "chest")
	var back := -INF
	for point in _points(model.mesh, "clothes"):
		if absf(point.y - between.y + BLADES) < 0.05 and absf(point.x) < 0.06:
			back = maxf(back, (chest * point).z)
	print("%s: EYES %s, EYES_FROM_CHEST %s, BACK %.3f" % [
		person, _bind(model.skin, "head") * between, chest * between, back])
	scene.free()


func _points(mesh: Mesh, what: String) -> PackedVector3Array:
	var found := PackedVector3Array()
	for i in mesh.get_surface_count():
		if what in mesh.surface_get_material(i).resource_name:
			found.append_array(mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX])
	return found


## Turns a spot on the model into one seen from this bone.
func _bind(skin: Skin, bone: String) -> Transform3D:
	for i in skin.get_bind_count():
		if skin.get_bind_name(i) == bone:
			return skin.get_bind_pose(i)
	return Transform3D.IDENTITY
