class_name Daylight
extends Node3D
## A clear afternoon: the sun, a photographed sky, and haze in the distance.

## The sun has to match where it is in the sky picture, or shadows look wrong.
const SUN_HEIGHT := 36.5
const SUN_SIDE := 116.0
const SUN_IN_PICTURE := -35.0
const SUNLIGHT := Color("fff1d6")
const HAZE := Color("b7c7d4")


func _init() -> void:
	add_child(_make_sun())
	var world := WorldEnvironment.new()
	world.environment = _make_air()
	add_child(world)


func _make_sun() -> DirectionalLight3D:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-SUN_HEIGHT, SUN_SIDE, 0)
	sun.light_color = SUNLIGHT
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.shadow_blur = 1.2
	sun.shadow_opacity = 0.92
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 90.0
	return sun


func _make_air() -> Environment:
	var picture := PanoramaSkyMaterial.new()
	picture.panorama = load("res://textures/sky.jpg")
	var air := Environment.new()
	air.background_mode = Environment.BG_SKY
	air.sky = Sky.new()
	air.sky.sky_material = picture
	air.sky_rotation.y = deg_to_rad(SUN_SIDE - SUN_IN_PICTURE)
	air.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	air.ambient_light_energy = 1.0
	air.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	air.tonemap_exposure = 1.0
	air.tonemap_white = 3.0
	air.fog_enabled = true
	air.fog_light_color = HAZE
	air.fog_density = 0.0022
	air.fog_sky_affect = 0.0
	return air
