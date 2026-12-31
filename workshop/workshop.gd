class_name Workshop
extends Node3D
## The spot on the hilltop where a cart is built. It shows the cart and passes on what the
## builder wants changed. It never changes the plan itself, because in an online game the
## host does that.

## See Blueprint for what an edit looks like.
signal edit_wanted(edit: Array)
signal done_pressed
signal cart_picked(index: int)

const PLACE := Vector2(0, 106)
## How high the deck stands, so you can reach under it.
const DECK_HEIGHT := 1.0
const START := Vector3(2.6, 0, 3.4)

var cart: Cart
var plan: Array[PlannedPart] = []

var _builder := Builder.new()
var _hands := Hands.new(self, _builder)
var _balance := BalanceMarker.new()
var _hud := WorkshopHud.new()
var _shelf := PartsPanel.new()
## Only the host decides when building is over, and which cart to start from.
var _is_host: bool
## Something changed since the cart was last judged.
var _is_stale := false


func _init(is_host: bool) -> void:
	_is_host = is_host
	position = Hill.on_ground(PLACE.x, PLACE.y)
	add_child(WorkshopScenery.new(DECK_HEIGHT))
	_balance.position.y = DECK_HEIGHT
	_builder.position = START
	for node: Node in [_builder, _hands, _balance, _hud, _shelf]:
		add_child(node)


func _ready() -> void:
	_hud.start(_is_host)
	_shelf.start(_is_host)
	_hands.edit_wanted.connect(func(edit: Array) -> void: edit_wanted.emit(edit))
	_hands.changed.connect(func() -> void: _is_stale = true)
	_shelf.part_picked.connect(_on_part_picked)
	_shelf.cart_picked.connect(func(index: int) -> void: cart_picked.emit(index))
	_shelf.shown.connect(func(is_shown: bool) -> void: _hud.visible = not is_shown)
	_shelf.closed.connect(_builder.take_control)
	_builder.control_changed.connect(_hud.show_control)
	_builder.take_control()


## Shows the plan as it is now. Called after every change, by whoever made it.
func show_plan(new_plan: Array[PlannedPart]) -> void:
	plan = PlannedPart.copy(new_plan)
	if cart:
		cart.queue_free()
	cart = Cart.new(plan, "blue", CrashRun.PLAYER_TRIM)
	cart.freeze = true
	cart.contact_monitor = false
	cart.position.y = DECK_HEIGHT
	for part in cart.parts:
		if part.is_wheel():
			# On the road a wheel's solid part is smaller, but here you want to hit what you see.
			part.shape.shape.size = part.def.size
	add_child(cart)
	cart.set_physics_process(false)
	_hands.on_new_cart()
	_is_stale = true


## Lets go of the mouse, for example while another box is open.
func let_go() -> void:
	_builder.release_control()


## What the plan would be with the held part in it, for judging balance.
func _process(_delta: float) -> void:
	if not cart or not _is_stale:
		return
	_is_stale = false
	var check := CartCheck.of(_hands.plan_with_held())
	_balance.show_check(check)
	_hands.color_overloaded(check.overloaded)
	_hud.describe(check, _hands)


func _on_part_picked(type: String) -> void:
	_hands.take_new(type)
	_builder.take_control()


## Building keys come here first, because this is the newest part of the game's tree. Those
## that mean something else during a run do nothing here.
func _unhandled_key_input(event: InputEvent) -> void:
	if _use_key(event) or event.physical_keycode not in [KEY_O, KEY_F11, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event is not InputEventMouse:
		return
	if _builder.has_control:
		if not _builder.look(event):
			_hands.use(event)
	elif event is InputEventMouseButton and event.pressed:
		_builder.take_control()


func _use_key(event: InputEvent) -> bool:
	if not event.pressed or event.is_echo():
		return false
	if _builder.has_control and _hands.use(event):
		return true
	match event.physical_keycode:
		KEY_TAB, KEY_E:
			_builder.release_control()
			_shelf.open()
		KEY_ENTER, KEY_KP_ENTER:
			if _is_host:
				_builder.release_control()
				done_pressed.emit()
		KEY_ESCAPE:
			if not _builder.has_control:
				return false
			_builder.release_control()
		_:
			return false
	return true
