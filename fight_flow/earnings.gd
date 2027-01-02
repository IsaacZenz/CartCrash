class_name Earnings
extends RefCounted
## Gives the team of this computer what a run brings in: whatever reaches your bin, and the prize for winning. Takes
## the cash that falls out when your Little Guy is knocked off.
## A friend's computer does the same with its copy of the shop.

var _shop: Shop
## Null on a friend's computer, because the host keeps the saved game.
var _progress: Progress


func _init(run: CrashRun, shop: Shop, progress: Progress) -> void:
	_shop = shop
	_progress = progress
	run.crowd.banked.connect(_on_banked)
	run.purse.spilled.connect(_on_cash_spilled)
	run.course.struck.connect(_on_struck.bind(run.course))
	run.decided.connect(_on_decided.bind(run))


func _on_banked(team: String, _bodies: Array, amount: Dictionary, perfect: String) -> void:
	if team == Teams.mine:
		_earn(amount, perfect)


func _on_cash_spilled(_at: Vector3, amount: int, _wads: Array[LooseScrap]) -> void:
	_shop.lose_cash(amount)
	_save()


## Some things on the road belong to someone.
func _on_struck(number: int, _at: Vector3, team: String, course: Course) -> void:
	var bill := course.obstacle(number).def.bill
	if team == Teams.mine and bill:
		_shop.lose_cash(bill)
		_save()


func _on_decided(crashed: bool, run: CrashRun) -> void:
	var survivor := Standings.survivor(run.mine())
	if crashed and survivor:
		_earn({"cash": survivor.def.survival_bonus}, "")
	if run.is_won():
		_earn({"cash": run.setup.prize}, "")
		# On a friend's computer too: everyone gets a token of their own.
		Wardrobe.mine.earn_token()
	if Ceremony.is_earned(run):
		Wardrobe.mine.earn_trophies()


func _earn(amount: Dictionary, perfect: String) -> void:
	_shop.earn(amount, perfect)
	_save()


func _save() -> void:
	if _progress:
		_progress.save_shop()
