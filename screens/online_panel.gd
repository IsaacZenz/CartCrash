class_name OnlinePanel
extends CanvasLayer
## The box for playing with friends. O opens and closes it.

signal host_pressed
## Host without internet, for people in the same home.
signal home_pressed
signal join_pressed(address: String)
signal leave_pressed
signal switched(is_open: bool)

var _box := SignBoard.new(false, 24).solid()
var _news := Words.on_paper(18)
var _address := AddressBox.new()
var _host := Words.button("Host a game", func() -> void: host_pressed.emit())
var _invite := InviteButton.new()
var _home := Words.button("No internet? Host for your home only", func() -> void: home_pressed.emit(), 17)
var _leave := Words.button("Stop playing together", func() -> void: leave_pressed.emit())


func _ready() -> void:
	layer = 2
	_box.custom_minimum_size.x = 560
	_box.theme = ShopLook.theme()
	_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_box.visible = false
	_box.visibility_changed.connect(func() -> void: switched.emit(_box.visible))
	var root := Words.layer()
	add_child(root)
	Spots.put(root, _box, Control.PRESET_CENTER)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 14)
	_box.add_child(rows)
	_address.join_pressed.connect(func(address: String) -> void: join_pressed.emit(address))
	_news.visible = false
	var title := Words.title(34, "Play with friends")
	for row: Control in [
			title, _host, _invite, _news, _address, _leave, _home, Words.on_paper(15, "O or Esc: close")]:
		rows.add_child(row)


func toggle() -> void:
	if _box.visible:
		close()
		return
	_address.look_for_code()
	open()
	var first: Button = _host if _host.visible else _invite
	first.grab_focus()


func open() -> void:
	_box.visible = true


func close() -> void:
	_box.visible = false


## Shows the button for your code, or hides it when there is none.
func offer(code: String) -> void:
	_invite.offer(code)
	_host.visible = code == ""
	_home.visible = code == ""


func say(words: String) -> void:
	_news.text = words
	_news.visible = words != ""


## While the box is open, keys are for it and not for the game.
func _input(event: InputEvent) -> void:
	if _box.visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void:
	if _box.visible:
		if event.is_pressed() and event.physical_keycode == KEY_O:
			close()
		get_viewport().set_input_as_handled()

