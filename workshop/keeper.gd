class_name Keeper
extends Node3D
## A shopkeeper. Sways a little while waiting, and reacts when someone buys or sells something.

## For each shop: the model in players/people, how high the voice is, and what they do. See KeeperActs.
const KINDS := {
	"scrap": {model = "shopkeeper", voice = 0.85, buy = "cheer", sell = "stash"},
	"gear": {model = "gearkeeper", voice = 1.5, buy = "spin", sell = "weigh"},
}
const BODY_SCALE := 0.98
## Sounds of each kind of deal: the money and the voice.
const SOUNDS := {"buy": ["register", "hey"], "sell": ["coins", "hmm"]}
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


## `which` is a name from KINDS.
func _init(which: String, at: Vector3) -> void:
	_which = which
	_home = at
	position = at
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_model = PersonModel.new(KINDS[which].model, BODY_SCALE)
	add_child(_model)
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
	for what: String in SOUNDS:
		_seen[what] = Deals.count(shop, _which + " " + what)


func react(what: String) -> void:
	pose.start(KINDS[_which][what])
	_money.stream = load("res://sounds/%s.wav" % SOUNDS[what][0])
	_money.play()
	_voice.stream = load("res://sounds/%s.wav" % SOUNDS[what][1])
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


## Undo makes the count go down, and that isn't a deal.
func _look_for_deals() -> void:
	for what: String in SOUNDS:
		var count := Deals.count(_shop, _which + " " + what)
		if count > _seen[what]:
			react(what)
		_seen[what] = count
