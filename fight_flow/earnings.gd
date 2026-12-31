class_name Earnings
extends RefCounted
## Gives your team what a run brings in: whatever reaches your bin, and the prize for winning.
## A friend's computer does the same with its copy of the shop.

var _shop: Shop
## Null on a friend's computer, because the host keeps the saved game.
var _progress: Progress


func _init(run: CrashRun, shop: Shop, progress: Progress) -> void:
	_shop = shop
	_progress = progress
	run.crowd.banked.connect(_on_banked)
	run.decided.connect(_on_decided.bind(run))


func _on_banked(team: String, _bodies: Array, amount: Dictionary, perfect: String) -> void:
	if team == "blue":
		_earn(amount, perfect)


func _on_decided(crashed: bool, run: CrashRun) -> void:
	if crashed and run.survivor():
		_earn({"cash": run.survivor().def.survival_bonus}, "")
	if run.is_won():
		_earn({"cash": run.setup.prize}, "")


func _earn(amount: Dictionary, perfect: String) -> void:
	_shop.earn(amount, perfect)
	if _progress:
		_progress.save_shop()
