class_name TriggerKeys
extends Node
## The number keys during a ride. They fire what is on the cart, if you are the one at the
## controls. A friend's keys go to the host, who does the firing.

var _online: Online
var _run: CrashRun
var _list := TriggerList.new()


func _init(online: Online) -> void:
	_online = online
	online.fire_asked.connect(func(number: int) -> void: _run.fire("passenger", number))
	add_child(_list)


func follow(run: CrashRun) -> void:
	_run = run
	_list.follow(run, _my_seat())


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.is_echo():
		return
	press(number_of(event.physical_keycode))


func press(number: int) -> void:
	if number and _run.player.triggers.operator() == _my_seat():
		if _online.is_guest():
			_online.ask_fire(number)
		else:
			_run.fire(_my_seat(), number)


## 1 to 9, or 0 for any other key.
static func number_of(key: Key) -> int:
	for first: Key in [KEY_0, KEY_KP_0]:
		if key > first and key <= first + Triggers.MOST:
			return key - first
	return 0


func _my_seat() -> String:
	return "passenger" if _online.is_guest() else "driver"
