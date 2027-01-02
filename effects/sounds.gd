class_name Sounds
extends Node
## Plays the generated placeholder sounds.

var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _rumble := AudioStreamPlayer.new()
var _rumble_bus := 0


func _ready() -> void:
	_load_sounds()
	_start_rumble()


func play(sound: String, volume_db := 0.0) -> void:
	var player := _players[_next]
	_next = (_next + 1) % _players.size()
	player.stream = _streams[sound]
	player.volume_db = volume_db
	player.pitch_scale = randf_range(0.92, 1.08) if sound not in ["win", "lose"] else 1.0
	player.play()


func set_rumble(speed: float) -> void:
	var loudness := clampf(speed / 22.0, 0.0, 1.0)
	AudioServer.set_bus_volume_db(_rumble_bus, linear_to_db(maxf(loudness * 0.7, 0.0001)))
	_rumble.pitch_scale = 0.7 + loudness * 0.9


func _load_sounds() -> void:
	for sound in ["crack1", "crack2", "crack3", "boom", "yelp", "pop", "win", "lose", "swish", "bonk", "grab", "bank",
			"whoosh", "cluck", "shatter", "saw", "honk", "twang", "click", "zap", "moo", "growl", "thud", "beep", "smash",
			"cannon"]:
		_streams[sound] = load("res://sounds/%s.wav" % sound)
	for i in 14:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)


func _start_rumble() -> void:
	# The rumble changes every frame, so its volume is set on its own mixer
	# channel. That is a plain number, unlike a player's volume, which the engine
	# rebuilds and hands to the sound thread each time.
	# The replay theatre has sounds of its own, and uses the same channel while the game behind it is quiet.
	_rumble_bus = AudioServer.get_bus_index("Rumble")
	if _rumble_bus < 0:
		AudioServer.add_bus()
		_rumble_bus = AudioServer.bus_count - 1
		AudioServer.set_bus_name(_rumble_bus, "Rumble")
	AudioServer.set_bus_volume_db(_rumble_bus, -80.0)
	_rumble.stream = load("res://sounds/rumble.wav")
	_rumble.bus = "Rumble"
	add_child(_rumble)
	_rumble.play()
