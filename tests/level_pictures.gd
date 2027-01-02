class_name LevelPictures
extends Node
## Takes pictures of every place, to look at. Needs a screen, or xvfb-run.
## godot --fixed-fps 30 -- --level-pictures=/tmp/pictures --places=farmland,city

var _game: Node
var _folder: String
var _names: Array[String] = Level.ORDER.duplicate()
var _camera := Camera3D.new()


static func from_command_line(game: Node) -> LevelPictures:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--level-pictures="):
			return LevelPictures.new(game, arg.get_slice("=", 1))
	return null


func _init(game: Node, folder: String) -> void:
	_game = game
	_folder = folder
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--places="):
			_names.assign(arg.get_slice("=", 1).split(","))


func follow(_run: CrashRun) -> void:
	pass


## A spot on the ground, or this far above it.
func _at(x: float, z: float, above := 0.0) -> Vector3:
	return _game.run.context.ground.on_ground(x, z) + Vector3.UP * above


func _ready() -> void:
	_camera.far = 800.0
	add_child(_camera)
	await get_tree().process_frame
	_game._hud.visible = false
	for name in _names:
		_game.duel.go_to(Level.ORDER.find(name) * Level.RIVALS_EACH + 2)
		_game.begin_run()
		_game._hud.visible = false
		_camera.make_current()
		await _show_place(name)
		await _show_hilltop(name)
	get_tree().quit()


## The corner with the mirror and the gear shop, where nothing may be in the way.
func _show_hilltop(name: String) -> void:
	_game.open_build()
	_camera.make_current()
	var middle: float = _game.run.context.ground.workshop_z()
	await _shoot(name + "_hilltop", _at(2, middle - 5.0, 3.0), _at(-3, middle + 6.0, 1.0))
	_game.build.close()


func _show_place(name: String) -> void:
	var ground: Ground = _game.run.context.ground
	var top := ground.level.length - 18.0
	await _shoot(name + "_road", _at(ground.road_x(top), top, 3.0), _at(0, 20))
	await _shoot(name + "_valley", _at(6, 26, 3.0), _at(-6, -30, 3.0))
	var seen := {}
	for thing in _game.run.course.things + _game.run.course.traps:
		if not seen.has(thing.def.title) and thing is not Shopper:
			seen[thing.def.title] = true
			if thing is Trap:
				thing.set_process(false)
				thing._look.show_danger(true, 1.0)
			var at: Vector3 = thing.global_position
			var eye := Vector3(at.x + 2.6 * (-1.0 if at.x > 0 else 1.0), 0, at.z + 4.0)
			eye.y = ground.height(eye.x, eye.z) + 1.8
			await _shoot("%s_%s" % [name, thing.def.look], eye, at)


func _shoot(name: String, from: Vector3, to: Vector3) -> void:
	_camera.look_at_from_position(from, to)
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [_folder, name])
