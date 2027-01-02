class_name TriggerKeys
extends Node
## The number keys during a ride. They fire what is on the cart, if you are the one at the
## controls. Space fires the weapon on your swivel platform. A friend's keys go to the host, who does the
## firing.

var _online: Online
var _run: CrashRun
var _list := TriggerList.new()


func _init(online: Online) -> void:
	_online = online
	online.fire_asked.connect(func(team: String, seat: String, number: int) -> void:
		_run.fire(team, seat, number))
	add_child(_list)


func follow(run: CrashRun) -> void:
	_run = run
	_list.follow(run)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.is_echo():
		return
	if event.physical_keycode == KEY_SPACE:
		press(_run.mine().triggers.loaded_gun(_run.my_seat))
	else:
		press(number_of(event.physical_keycode))


func press(number: int) -> void:
	var all := _run.mine().triggers.all()
	if number and number <= all.size() and _run.mine().triggers.who_fires(all[number - 1]) == _run.my_seat:
		if _online.is_guest():
			_online.ask_fire(number)
		else:
			_run.fire(Teams.mine, _run.my_seat, number)


## 1 to 9, or 0 for any other key.
static func number_of(key: Key) -> int:
	for first: Key in [KEY_0, KEY_KP_0]:
		if key > first and key <= first + Triggers.MOST:
			return key - first
	return 0
