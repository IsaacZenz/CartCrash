class_name Workshop
extends Node3D
## The spot on the hilltop where a cart is built. It shows the cart and passes on what the
## builder wants changed. It never changes the plan itself, because in an online game the
## host does that.

## See Blueprint for what an edit looks like.
signal edit_wanted(edit: Array)
## You step up to the stand, or away from it.
signal counter_wanted(wants_in: bool)
## The fortune teller had something for the team.
signal prize_won(amount: Dictionary)

## How far behind the top of the slope it is.
const BEHIND := 12.0
## How high the deck stands, so you can reach under it.
const DECK_HEIGHT := 1.0
const START := Vector3(2.4, 0, 3.6)
## Within this many metres of your cart you see how it is doing.
const CLOSE := 4.6
const STAND := Vector3(5.0, 0, 3.2)

var cart: Cart
var plan: Array[PlannedPart] = []
var shop: Shop
var ladder: LadderPusher
var lever: LeverCorner

var _builder := Builder.new()
var _hands := Hands.new(self, _builder)
var _balance := BalanceMarker.new()
var _hud := WorkshopHud.new()
var _stand := ShopStand.new()
var _panel: ShopPanel
var _seller := Seller.new(self, _hands, _stand, _builder)
var _gear_corner: GearCorner
var _corner := FortuneCorner.new(_builder)
## Someone else is being served.
var _is_busy := false
## Set from asking to be served until you leave, because the host's answer takes a moment.
var _wants_in := false
## Something changed since the cart was last judged.
var _is_stale := false


## `my_person` returns the name of who you play.
func _init(from: Shop, my_person: Callable) -> void:
	shop = from
	_panel = ShopPanel.new(shop)
	ladder = LadderPusher.new(_builder, _hands)
	_stand.keeper.watch(shop)
	_gear_corner = GearCorner.new(self, _builder, my_person)
	lever = LeverCorner.new(_builder)
	position = Hill.on_ground(0, place_z())
	add_child(WorkshopScenery.new(DECK_HEIGHT))
	_balance.position.y = DECK_HEIGHT
	_builder.position = START
	_stand.position = Hill.on_ground(STAND.x, place_z() + STAND.z) - position
	_stand.rotation.y = atan2(-STAND.x, -STAND.z) + PI
	for node: Node in [_stand, _builder, _hands, _balance, _hud, _panel, _seller, _gear_corner, _corner, lever, ladder]:
		add_child(node)


static func place_z() -> float:
	return Hill.level.length + BEHIND


func _ready() -> void:
	_hands.edit_wanted.connect(func(edit: Array) -> void: edit_wanted.emit(edit))
	_hands.changed.connect(func() -> void: _is_stale = true)
	_seller.sale_wanted.connect(func(id: int) -> void: edit_wanted.emit(["sell", id]))
	_panel.part_picked.connect(_on_part_picked)
	_panel.unlock_wanted.connect(func(type: String) -> void: edit_wanted.emit(["unlock", type]))
	_corner.prize_won.connect(func(amount: Dictionary) -> void: prize_won.emit(amount))
	for box: Node in [_panel, _corner]:
		box.shown.connect(func(is_shown: bool) -> void: _hud.visible = not is_shown)
	_panel.closed.connect(_leave_stand)
	_builder.control_changed.connect(_hud.show_control)
	_builder.take_control()


## Shows the plan as it is now. Called after every change, by whoever made it.
func show_plan(new_plan: Array[PlannedPart]) -> void:
	plan = PlannedPart.copy(new_plan)
	_gear_corner.dress_crew()
	if cart:
		cart.queue_free()
	cart = DisplayCart.make(plan, DECK_HEIGHT)
	add_child(cart)
	cart.set_physics_process(false)
	_hands.on_new_cart()
	_is_stale = true


## False when the cart has to be drawn again.
func shows(other: Array[PlannedPart]) -> bool:
	return cart != null and not _gear_corner.is_new() and PlannedPart.to_rows(plan) == PlannedPart.to_rows(other)


## The host says whose turn it is at the stand. `me` is this computer's number.
func serve(customer: int, me: int) -> void:
	# What the team owns may have changed.
	_is_stale = true
	_is_busy = customer not in [Counter.NOBODY, me]
	if customer == me and _wants_in and not _panel.is_open():
		_builder.release_control()
		_panel.open()
	elif _panel.is_open():
		_panel.refresh()


## Lets go of the mouse, for example while another box is open.
func let_go() -> void:
	_builder.release_control()


## Uses the mouse again after let_go().
func take_back() -> void:
	if not _is_menu_open():
		_builder.take_control()


## What the plan would be with the held part in it, for judging balance.
func _process(_delta: float) -> void:
	var hints: Array[String] = [lever.hint(), ladder.hint(), _corner.hint(), _gear_corner.hint(_stand)]
	_hud.show_place(hints, Vector2(_builder.position.x, _builder.position.z).length() < CLOSE)
	if not cart or not _is_stale:
		return
	_is_stale = false
	var check := CartCheck.of(_hands.plan_with_held())
	_balance.show_check(check)
	_hands.color_overloaded(check.overloaded)
	_hud.describe(check, _hands, shop)


func _on_part_picked(type: String) -> void:
	edit_wanted.emit(["take", type])
	_hands.take_new(type)
	_leave_stand()


func _leave_stand() -> void:
	_wants_in = false
	_builder.take_control()
	counter_wanted.emit(false)


func _visit_stand() -> void:
	if ladder.use() or lever.use() or _corner.use() or _gear_corner.use():
		return
	if not _stand.is_close(_builder.global_position):
		_hud.tell("The scrap shop is over there, under the striped roof")
	elif _is_busy:
		_hud.tell("Someone else is being served. Wait your turn")
	elif _seller.is_asking():
		_hud.tell(_seller.accept())
	else:
		_wants_in = true
		counter_wanted.emit(true)


## Building keys come here first, because this is the newest part of the game's tree. Those
## that mean something else during a run do nothing here.
func _unhandled_key_input(event: InputEvent) -> void:
	if _use_key(event) or event.physical_keycode not in [KEY_O, KEY_F11, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	# The shop needs the pointer, also when you scroll past the end of its list.
	if event is not InputEventMouse or _is_menu_open():
		return
	if _builder.has_control:
		if ladder.is_called_by(event) or _seller.is_called_by(event):
			_visit_stand()
		elif not _builder.look(event):
			_hands.use(event)
	elif event is InputEventMouseButton and event.pressed:
		# Scrolling counts as pressing a button too, but only a real click takes the mouse back.
		if event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			_builder.take_control()


func _is_menu_open() -> bool:
	return _panel.is_open() or _corner.is_open() or _gear_corner.panel.is_open()


func _use_key(event: InputEvent) -> bool:
	if not event.pressed or event.is_echo():
		return false
	if _builder.has_control and _hands.use(event):
		return true
	match event.physical_keycode:
		KEY_E:
			_visit_stand()
		KEY_ENTER, KEY_KP_ENTER:
			_hud.tell("Pull the big lever in front of the cart to start")
		_:
			return false
	return true
