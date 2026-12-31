class_name Finishes
## What things are made of. Each finish is tinted with a color, so one wood texture does
## for every wooden part.

const FOLDER := "res://textures/%s.jpg"
## name: [picture, bumps, roughness, metallic, how many times it repeats per metre]
const ALL := {
	"plain": ["", "", 0.85, 0.0, 1.0],
	"paint": ["paint", "", 0.55, 0.0, 0.9],
	"wood": ["wood", "wood_normal", 0.8, 0.0, 0.8],
	"metal": ["metal", "", 0.5, 0.35, 0.7],
	"fabric": ["fabric", "fabric_normal", 0.95, 0.0, 2.2],
	"bark": ["bark", "bark_normal", 0.95, 0.0, 1.0],
	"rubber": ["", "", 0.9, 0.0, 1.0],
	"ceramic": ["", "", 0.12, 0.0, 1.0],
	"gold": ["", "", 0.28, 0.9, 1.0],
}

## Kept, because loading one again in the middle of a crash takes long enough to see.
static var _pictures := {}


## Makes a new material each time, because worn parts change theirs.
static func make(finish: String, color: Color) -> StandardMaterial3D:
	var info: Array = ALL[finish]
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = info[2]
	material.metallic = info[3]
	if info[0]:
		material.albedo_texture = _picture(info[0])
		material.uv1_triplanar = true
		material.uv1_scale = Vector3.ONE * info[4]
	if info[1]:
		material.normal_enabled = true
		material.normal_texture = _picture(info[1])
	return material


static func _picture(name: String) -> Texture2D:
	if not _pictures.has(name):
		_pictures[name] = load(FOLDER % name)
	return _pictures[name]
