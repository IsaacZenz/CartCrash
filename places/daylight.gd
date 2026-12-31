class_name Daylight
extends Node3D
## The sun and the sky.


func _init() -> void:
	add_child(_make_sun())
	var world := WorldEnvironment.new()
	world.environment = _make_sky()
	add_child(world)


func _make_sun() -> DirectionalLight3D:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -40, 0)
	sun.light_energy = 0.85
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	return sun


func _make_sky() -> Environment:
	var material := ProceduralSkyMaterial.new()
	material.sky_top_color = Color("4f9fe0")
	material.sky_horizon_color = Color("cfe9f5")
	material.ground_horizon_color = Color("cfe9f5")
	material.ground_bottom_color = Color("8fc07a")
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = material
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.42
	return env
