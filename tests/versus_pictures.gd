class_name VersusPictures
extends PretendPlayer
## Takes pictures of a versus match from both sides, to look at, without a second computer.
## xvfb-run godot --resolution 1920x1080 --fixed-fps 60 -- --versus-pictures --shots=/tmp/pictures

const SCAVENGE := 12.0


static func from_command_line(game: Node) -> VersusPictures:
	return VersusPictures.new(game) if "--versus-pictures" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	# Drawing is only on for a picture. That needs --fixed-fps.
	RenderingServer.render_loop_enabled = false
	MatchFile.path = MatchFile.TEST_PATH
	MatchFile.clear()
	seed(6)
	await _wait(5)
	_game.door.menu.visible = false
	_game.versus.start()
	_game.begin_run()
	_game._on_door_switched(false)
	_fill_roster()
	await _wait(20)
	await _shoot("lobby")
	_game.versus.start_match(true)
	_game.versus.clock.ready_teams = {Teams.RED: "dolores"}
	await _wait(30)
	await _shoot("workshop")
	for team: String in Teams.BOTH:
		await _play_as(team)
	Teams.mine = Teams.BLUE
	_game.versus.bout.score = {Teams.BLUE: 1, Teams.RED: 3}
	_game.begin_run()
	await _wait(300)
	await _shoot("party")
	await _key(KEY_SPACE)
	_expect(not _game.ceremony.is_on() and _game.versus.lobby.screen.visible, "Space goes back to the lobby")
	await _shoot("lobby_again")
	MatchFile.clear()
	_finish("VERSUS PICTURES")


func follow(run: CrashRun) -> void:
	run.scavenge_time = SCAVENGE


## Pretends that three friends came in.
func _fill_roster() -> void:
	var roster: Roster = _game.online.casting.roster
	var people := ["dolores", "june", "gus"]
	for i in people.size():
		roster.join(i + 2)
		roster.pick(i + 2, people[i])
	_game.versus.change_crew()


func _play_as(team: String) -> void:
	_game.build.close()
	Teams.mine = team
	_game.versus.ride()
	var run: CrashRun = _game.run
	run.scavenge.bots = ["passenger"]
	await _wait(20)
	await _shoot(team + "_before")
	while run.phase <= CrashRun.Phase.CRASH:
		await _wait(1)
	await _wait(120)
	await _shoot(team + "_grab")
	run.scavenge.people[0].brawler.take_hit(5.0, Vector3.FORWARD, run.scavenge.people[3])
	await _wait(40 + int(Scavenger.OUT_TIME * 60.0))
	await _shoot(team + "_bubble")
	while run.phase != CrashRun.Phase.RESULT:
		await _wait(1)
	await _wait(30)
	await _shoot(team + "_result")
