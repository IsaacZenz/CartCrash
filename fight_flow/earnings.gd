class_name Earnings
extends RefCounted
## Gives your team what a run brings in: whatever reaches your bin, and the prize for winning.
## A friend's computer does the same with its copy of the shop.

var _shop: Shop
## Off in tests and on a friend's computer, so they don't touch what you saved.
var _saves: bool


func _init(run: CrashRun, shop: Shop, saves: bool) -> void:
	_shop = shop
	_saves = saves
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
	if _saves:
		ShopFile.save(_shop)
