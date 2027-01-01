class_name Keeper
extends Node3D
## A shopkeeper. Sways a little while waiting, and reacts when someone buys or sells something.

## For each shop: the model in players/people, how high the voice is, and what they do. See KeeperActs.
const KINDS := {
	"scrap": {model = "shopkeeper", voice = 0.85, buy = "cheer", sell = "stash"},
	"gear": {model = "gearkeeper", voice = 1.5, buy = "spin", sell = "weigh"},
}
const BODY_SCALE := 0.98
## The sound of the money for each kind of deal.
const MONEY := {"buy": "register", "sell": "coins"}
## What they may say about it: happy when you buy, grumbling when you sell.
const WORDS := {"buy": ["hey", "woohoo", "haha"], "sell": ["hmm", "hrmph", "tuttut"]}
## Seconds from the money to the voice.
const BREATH := 0.18

var pose := KeeperPose.new()

var _which: String
var _model: PersonModel
var _plan := BodyPlan.make(BODY_SCALE)
var _home := Vector3.ZERO
var _age := 0.0
var _shop: Shop
## How many deals of each kind there were when last looked at.
var _seen := {}
var _money := AudioStreamPlayer3D.new()
var _voice := AudioStreamPlayer3D.new()
## Picks something else to say each time, for each kind of deal.
var _lines := {}


## `which` is a name from KINDS.
func _init(which: String, at: Vector3) -> void:
	_which = which
	_home = at
	position = at
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_model = PersonModel.new(KINDS[which].model, BODY_SCALE)
	add_child(_model)
	for what: String in WORDS:
		_lines[what] = _mix(WORDS[what])
	_voice.pitch_scale = KINDS[which].voice
	for player: AudioStreamPlayer3D in [_money, _voice]:
		player.position.y = 1.5
		player.unit_size = 5.0
		add_child(player)


## Reacts to deals in this shop from now on.
func watch(shop: Shop, is_silent := false) -> void:
	_shop = shop
	for player: AudioStreamPlayer3D in [_money, _voice]:
		player.volume_linear = 0.0 if is_silent else 0.7
	for what: String in MONEY:
		_seen[what] = Deals.count(shop, _which + " " + what)


func react(what: String) -> void:
	pose.start(KINDS[_which][what])
	_money.stream = load("res://sounds/%s.wav" % MONEY[what])
	_money.play()
	_voice.stream = _lines[what]
	get_tree().create_timer(BREATH).timeout.connect(_voice.play)


func _process(delta: float) -> void:
	if _shop:
		_look_for_deals()
	_age += delta
	pose.step = _age * 1.6
	pose.effort = 0.06
	pose.go_on(delta)
	_model.pose(pose.places(_plan))
	position = _home + Vector3.UP * pose.rise()
	rotation.y = pose.turn()


func _mix(words: Array) -> AudioStreamRandomizer:
	var mix := AudioStreamRandomizer.new()
	mix.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
	for word: String in words:
		mix.add_stream(-1, load("res://sounds/%s.wav" % word))
	return mix


## Undo makes the count go down, and that isn't a deal.
func _look_for_deals() -> void:
	for what: String in MONEY:
		var count := Deals.count(_shop, _which + " " + what)
		if count > _seen[what]:
			react(what)
		_seen[what] = count
