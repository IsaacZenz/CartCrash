class_name ScrapBin
extends Node3D
## A dumpster beside the road. Whatever you carry close to it goes in.

const REACH := 2.4
const SIZE := Vector3(1.7, 1.1, 1.1)
const PLACES := {Teams.BLUE: Vector2(-9.0, 11.0), Teams.RED: Vector2(9.0, -11.0)}
const COLORS := {Teams.BLUE: Color("2f62a8"), Teams.RED: Color("a8362f")}

var team: String

var _sign := Label3D.new()


func _init(team_name: String, ground: Ground) -> void:
	team = team_name
	var place: Vector2 = PLACES[team]
	position = ground.on_ground(place.x, place.y)
	rotation.y = PI / 2.0
	var color: Color = COLORS[team]
	var middle := Vector3.UP * SIZE.y / 2.0
	for way in [-0.5, 0.5]:
		add_child(Meshes.box(Vector3(SIZE.x, SIZE.y, 0.06), color, middle + Vector3(0, 0, SIZE.z * way), "paint"))
		add_child(Meshes.box(Vector3(0.06, SIZE.y, SIZE.z), color, middle + Vector3(SIZE.x * way, 0, 0), "paint"))
	add_child(Meshes.box(Vector3(SIZE.x, 0.08, SIZE.z), color, Vector3(0, 0.1, 0), "paint"))
	for x in [-0.4, 0.0, 0.4]:
		var rib := Vector3(0.07, SIZE.y * 0.9, SIZE.z + 0.12)
		add_child(Meshes.box(rib, color.darkened(0.3), middle + Vector3(x * SIZE.x, 0, 0), "paint"))
	_add_solid()
	_add_sign()


func is_close(to: Vector3) -> bool:
	var gap := to - global_position
	return Vector2(gap.x, gap.z).length() < REACH


func _add_solid() -> void:
	var solid := StaticBody3D.new()
	# Only people bump into it. A stray cart rolls through instead of losing parts.
	solid.collision_layer = Layers.WALKERS
	solid.collision_mask = 0
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = SIZE
	shape.position.y = SIZE.y / 2.0
	solid.add_child(shape)
	add_child(solid)


func show_sign() -> void:
	_sign.visible = true


## Readable from anywhere, so nobody has to search for it.
func _add_sign() -> void:
	var words := _sign
	words.visible = false
	words.text = "YOUR BIN" if team == Teams.mine else "THEIR BIN"
	words.modulate = COLORS[team].lightened(0.45)
	words.outline_size = 14
	words.font = SignLook.title_font()
	words.font_size = 44
	words.fixed_size = true
	words.pixel_size = 0.0009
	words.no_depth_test = team == Teams.mine
	words.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	words.position.y = 2.1
	add_child(words)
