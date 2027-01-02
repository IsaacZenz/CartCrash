class_name Daylight
extends Node3D
## The sun, the sky and the haze in the distance, the way the place wants them.

## The sun has to match where it is in the sky picture, or shadows look wrong.
const SUN_HEIGHT := 36.5
const SUN_SIDE := 116.0
const SUN_IN_PICTURE := -35.0

var _place: Place


func _init(place: Place) -> void:
	_place = place
	add_child(_make_sun())
	var world := WorldEnvironment.new()
	world.environment = _make_air()
	add_child(world)


func _make_sun() -> DirectionalLight3D:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-SUN_HEIGHT, SUN_SIDE, 0)
	sun.light_color = _place.sunlight
	sun.light_energy = _place.sun_energy
	sun.shadow_enabled = true
	sun.shadow_blur = 1.2
	sun.shadow_opacity = 0.92
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 90.0
	return sun


func _make_air() -> Environment:
	var air := Environment.new()
	air.background_mode = Environment.BG_SKY
	air.sky = Sky.new()
	air.sky.sky_material = _make_sky()
	air.sky_rotation.y = deg_to_rad(SUN_SIDE - SUN_IN_PICTURE) if _place.sky.is_empty() else 0.0
	air.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	air.ambient_light_energy = 1.0
	if _place.has_stars:
		# A black sky gives no light of its own.
		air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		air.ambient_light_color = Color("8fa6d0")
		air.ambient_light_energy = 0.7
	air.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	air.tonemap_exposure = 1.0
	air.tonemap_white = 3.0
	air.fog_enabled = true
	air.fog_light_color = _place.haze
	air.fog_density = _place.haze_density
	air.fog_sky_affect = 0.0
	return air


func _make_sky() -> Material:
	if _place.sky.is_empty():
		var picture := PanoramaSkyMaterial.new()
		picture.panorama = load("res://textures/sky.jpg")
		return picture
	if _place.has_stars:
		var space := ShaderMaterial.new()
		space.shader = load("res://places/shaders/stars.gdshader")
		return space
	var clear := ProceduralSkyMaterial.new()
	clear.sky_top_color = _place.sky[0]
	clear.sky_horizon_color = _place.sky[1]
	clear.ground_horizon_color = _place.sky[1]
	clear.ground_bottom_color = _place.sky[1].darkened(0.3)
	clear.sky_curve = 0.12
	clear.sun_angle_max = 12.0
	return clear
