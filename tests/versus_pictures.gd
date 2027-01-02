class_name VersusPictures
extends PretendPlayer
## Takes pictures of a versus duel from both sides, to look at, without a second computer.
## xvfb-run godot --resolution 1920x1080 --fixed-fps 60 -- --versus-pictures --shots=/tmp/pictures

const CASTS := {Teams.BLUE: ["hank"], Teams.RED: ["dolores"]}


static func from_command_line(game: Node) -> VersusPictures:
	return VersusPictures.new(game) if "--versus-pictures" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	# Drawing is only on for a picture. That needs --fixed-fps.
	RenderingServer.render_loop_enabled = false
	seed(6)
	await _wait(5)
	_game.go_home()
	await _wait(20)
	await _shoot("menu")
	_game.door.menu.visible = false
	_game.versus.start()
	_game.begin_run()
	_game._on_door_switched(false)
	await _wait(30)
	await _shoot("waiting")
	for team: String in Teams.BOTH:
		_game.versus.bout.casts[team].assign(CASTS[team])
	_game.versus.bout.carts = {Teams.BLUE: 2, Teams.RED: 3}
	for team: String in Teams.BOTH:
		await _play_as(team)
	Teams.mine = Teams.BLUE
	get_tree().quit()


func _play_as(team: String) -> void:
	Teams.mine = team
	_game.begin_run()
	var run: CrashRun = _game.run
	await _wait(30)
	await _shoot(team + "_before")
	_game.versus._note(CASTS[Teams.BLUE][0])
	await _wait(5)
	await _shoot(team + "_ready")
	_game.start_ride()
	while run.blue.global_position.distance_to(run.red.global_position) > 60.0:
		await _wait(1)
	await _shoot(team + "_rails")
	while run.phase == CrashRun.Phase.RIDE:
		await _wait(1)
	await _wait(20)
	await _shoot(team + "_crash")
	while run.phase != CrashRun.Phase.RESULT:
		await _wait(1)
	await _wait(30)
	await _shoot(team + "_result")
