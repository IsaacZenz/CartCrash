class_name SeatNames
extends Node
## The names over the seats of the cart while friends build together, so you can see whose seat the
## steering wheel goes on. Whoever it goes to drives.

## Above the middle of a sitting person, in metres. Each next seat has its name a line higher, so that
## people side by side don't cover each other's.
const HEIGHT := 0.62
const LINE := 0.15
const SIZE := 36
const DRIVES := Color("ffd35c")

var _workshop: Workshop
var _my_person: Callable
var _tell: Callable
## The cart that has its names already. A new one is drawn after each change.
var _named: Cart
## Who drove when this last looked, or "" before that.
var _driver := ""


## `my_person` returns the name of who you play, and `tell` shows a line of news.
func _init(workshop: Workshop, my_person: Callable, tell: Callable) -> void:
	_workshop = workshop
	_my_person = my_person
	_tell = tell


func _process(_delta: float) -> void:
	if _workshop.cart == _named:
		return
	_named = _workshop.cart
	_say_who_drives()
	if Crew.seats_of(_workshop.context.crew.cast).size() < 2:
		return
	for part in _named.parts:
		if part.type in Crew.SEATS:
			_name(part)


## It hangs from the person, so it goes away when they do.
func _name(part: CartPart) -> void:
	var label := FellowBuilder.name_label()
	label.text = _workshop.context.crew.name_in(part.type)
	if part.type == Crew.DRIVER:
		label.text += " drives"
		label.modulate = DRIVES
	label.font_size = SIZE
	label.position.y = HEIGHT + LINE * Crew.SEATS.find(part.type)
	part.visual.add_child(label)


func _say_who_drives() -> void:
	var now := _workshop.context.crew.cast[0]
	if _driver and now != _driver:
		_tell.call("You drive now" if now == _my_person.call() else now.capitalize() + " drives now")
	_driver = now
