class_name FortuneCorner
extends Node3D
## The fortune teller at the back of the hilltop, and the mirror with your dresser between it and the
## gear shop. It knows what E does there.

## Cash or materials for the team came out of the booth.
signal prize_won(amount: Dictionary)
## A box covers the screen now, or doesn't any more.
signal shown(is_shown: bool)

const BOOTH := Vector3(2.7, 0, 7.8)
const MIRROR := Vector3(-2.3, 0, 7.9)
const DRESSER := Vector3(-0.95, 0, 8.1)
## How close to the mirror you have to be.
const REACH := 2.0
## Where you stand to change clothes, how far you zoom in, and how far aside you look, so that the
## mirror is next to the list.
const STAND := 1.75
const ZOOM := 42.0
const ASIDE := 0.3
## Which way your body turns for each part of it.
const TURNS := {Vanity.Slot.HAT: 0.35, Vanity.Slot.FACE: 0.25, Vanity.Slot.NECK: 0.15, Vanity.Slot.BACK: 2.6}
const HELLO_TIME := 6.0

var _builder: Builder
var _booth := FortuneBooth.new()
var _mirror := LookingGlass.new()
var _dresser := Dresser.new()
var _body := MirrorBody.new()
var _card := FortuneCard.new()
var _panel := WardrobePanel.new()
var _noise := AudioStreamPlayer.new()
var _rng := RandomNumberGenerator.new()
## Won, but still in the booth.
var _coming: Prize
var _turn := 0.0
var _wanted_turn := 0.0
var _age := 0.0


func _init(builder: Builder) -> void:
	_builder = builder
	_builder.camera.set_cull_mask_value(LookingGlass.LAYER, false)
	for thing: Array in [[_booth, BOOTH], [_mirror, MIRROR], [_dresser, DRESSER]]:
		var node: Node3D = thing[0]
		node.position = _on_grass(thing[1])
		add_child(node)
	# The booth looks out of its front, and the mirror out of its back.
	_booth.rotation.y = atan2(BOOTH.x, BOOTH.z)
	_mirror.rotation.y = atan2(-MIRROR.x, -MIRROR.z)
	_dresser.rotation.y = _mirror.rotation.y - 0.12
	for node: Node in [_body, _card, _panel, _noise]:
		add_child(node)


func _ready() -> void:
	_booth.revealed.connect(_on_revealed)
	_panel.closed.connect(_on_panel_closed)
	_panel.turned_to.connect(func(slot: Vanity.Slot) -> void: _wanted_turn = TURNS[slot])
	Wardrobe.mine.changed.connect(_on_wardrobe_changed)
	_on_wardrobe_changed()


## E was pressed. Returns false when you are nowhere near.
func use() -> bool:
	if _booth.is_close(_eyes()):
		_ask()
	elif _is_at_mirror():
		_open_wardrobe()
	else:
		return false
	return true


func is_open() -> bool:
	return _panel.is_open()


func _ask() -> void:
	# Prizes from earlier games would give one team a head start.
	if _booth.is_busy() or Crew.is_battle():
		return
	_coming = Wardrobe.mine.play(_rng)
	if not _coming:
		return
	_card.think()
	_booth.tell_fortune()
	_play("fortune")


func _on_revealed() -> void:
	_card.show_fortune(Fortunes.tell(_rng), _coming)
	_booth.show_prize(_coming)
	_play("win" if _coming.is_new() else "toast")
	_hand_over()


## Cash and materials wait for the rabbit, or you would see them at the top of the screen first.
func _hand_over() -> void:
	var prize := _coming
	_coming = null
	if prize and prize.amount:
		prize_won.emit(prize.amount)


## When building ends during a vision, the team still gets its prize.
func _exit_tree() -> void:
	_hand_over()


func _open_wardrobe() -> void:
	_builder.position = to_local(_mirror.to_global(Vector3(0, 0, STAND)))
	_builder.velocity = Vector3.ZERO
	_builder.reset_physics_interpolation()
	_builder.release_control()
	_builder.face(to_local(_mirror.to_global(Vector3(0, 1.25, 0))))
	_builder.camera.rotation.y -= ASIDE
	_builder.camera.fov = ZOOM
	_turn = 0.0
	_card.clear()
	_panel.open()
	shown.emit(true)


func _on_panel_closed() -> void:
	_builder.camera.fov = Builder.FIELD
	_builder.face(to_local(_mirror.to_global(Vector3(0, 1.25, 0))))
	_builder.take_control()
	shown.emit(false)


func _on_wardrobe_changed() -> void:
	_dresser.lay_out(Wardrobe.mine)


func _process(delta: float) -> void:
	_age += delta
	var camera := _builder.camera
	var yaw := camera.global_rotation.y
	if _panel.is_open():
		_turn = lerpf(_turn, _wanted_turn, 1.0 - exp(-delta * 5.0))
		yaw = _mirror.global_rotation.y + _turn
	_body.stand(_builder.get_global_transform_interpolated().origin, yaw, delta)
	_mirror.reflect(camera.global_position, _panel.is_open(), delta)
	_booth.watch(camera.global_position)


## What E does here, or what you should know, or "".
func hint() -> String:
	var tokens := Wardrobe.mine.tokens
	if _panel.is_open() or _booth.is_busy() or not _builder.has_control:
		return ""
	if _booth.is_close(_eyes()):
		return _booth_hint(tokens)
	if _is_at_mirror():
		return "E: change clothes"
	if tokens and _age < HELLO_TIME and not Crew.is_battle():
		return "You have %s for Professor Probably, over at the booth" % _count(tokens)
	return ""


func _booth_hint(tokens: int) -> String:
	if Crew.is_battle():
		return "The professor doesn't pick sides. Come back after the match"
	if tokens:
		return "E: ask Professor Probably (%s)" % _count(tokens)
	return "You need a token. Knock out a rival's Little Guy, and keep yours"


func _count(tokens: int) -> String:
	return "%d token%s" % [tokens, "" if tokens == 1 else "s"]


func _is_at_mirror() -> bool:
	var spot := _mirror.to_local(_eyes())
	return spot.z > 0.0 and Vector2(spot.x, spot.z).length() < REACH


func _eyes() -> Vector3:
	return _builder.global_position


func _play(sound: String) -> void:
	_noise.stream = load("res://sounds/%s.wav" % sound)
	_noise.volume_db = -6.0
	_noise.play()


## The ground isn't quite flat.
func _on_grass(spot: Vector3) -> Vector3:
	var here := Workshop.place_z()
	return spot + Vector3.UP * (Hill.height(spot.x, here + spot.z) - Hill.height(0, here))
