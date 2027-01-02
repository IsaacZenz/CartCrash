class_name Ceremony
extends Node
## The party after you beat the last boss, back on the hill where it all started. It shows itself
## whenever a run comes with RunSetup.is_party, so a friend's computer needs nothing else. The host
## ends it by building the next cart.

## Seconds before it can end, so that the key you left the result with doesn't skip it.
const LEAST := 4.0

var _duel: Duel
var _run: CrashRun
var _clock := 0.0
## Null while there is nothing to celebrate.
var _stage: Stage
var _camera: Camera3D
var _view: CeremonyView
var _hud: CeremonyHud
var _is_guest := false
var _noises := {}


func _init(duel: Duel, build: BuildTime) -> void:
	_duel = duel
	build.opened.connect(close)
	for sound: String in ["fanfare", "crowd", "pop"]:
		_noises[sound] = AudioStreamPlayer.new()
		_noises[sound].stream = load("res://sounds/%s.wav" % sound)
		add_child(_noises[sound])
	_noises.crowd.volume_db = -9.0
	_noises.pop.volume_db = -8.0


func _ready() -> void:
	set_process(false)


## Whether this run beat the game.
static func is_earned(run: CrashRun) -> bool:
	return Level.new(run.setup.beaten).is_final() and run.is_won()


func is_on() -> bool:
	return _stage != null


func can_end() -> bool:
	return _clock > LEAST


## Returns whether there is a party now. When a friend comes or goes, it goes on where it was.
func follow(run: CrashRun, is_guest: bool) -> bool:
	_clear()
	if not run.setup.is_party:
		_clock = 0.0
		return false
	_run = run
	_is_guest = is_guest
	if _clock == 0.0:
		# A versus match is only for bragging rights.
		if not run.setup.versus:
			_hand_out()
		_noises.fanfare.play()
		_noises.crowd.play()
	_open()
	return true


func _hand_out() -> void:
	if WardrobeFile.is_spare():
		# In a test game you get here without winning, and nothing in it is real.
		Wardrobe.mine.earn_trophies()
	Wardrobe.mine.wear_trophies()


func close() -> void:
	_clear()
	_clock = 0.0
	_duel.is_party = false
	if is_instance_valid(_run):
		# Someone who joins from now on gets this run too, and is too late for the party.
		_run.setup.is_party = false


func _open() -> void:
	# Your real cart waits at the start, but here it has a stand of its own.
	_run.blue.visible = false
	_run.red.visible = _run.setup.versus.is_empty()
	_stage = Stage.new(_run.setup)
	add_child(_stage)
	_stage.party.popped.connect(_on_popped)
	_view = CeremonyView.new(_stage.winners, _run.my_seat if _stage.team == Teams.mine else "")
	_camera = Camera3D.new()
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_camera.near = 0.05
	_camera.far = 800.0
	_stage.add_child(_camera)
	_camera.make_current()
	_hud = CeremonyHud.new(_run.setup, _stage.team, _is_guest)
	add_child(_hud)
	set_process(true)
	_process(0.0)


func _clear() -> void:
	set_process(false)
	if _stage:
		_stage.queue_free()
		_hud.queue_free()
	_stage = null


func _process(delta: float) -> void:
	_clock += delta
	_view.move(_camera, _clock)
	_hud.show_at(_clock, can_end())
	if not _noises.crowd.playing and randf() < delta * 0.25:
		_noises.crowd.play()


func _on_popped() -> void:
	_noises.pop.pitch_scale = randf_range(0.7, 1.1)
	_noises.pop.play()
