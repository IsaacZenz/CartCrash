class_name Progress
extends RefCounted
## Puts a saved game into the Duel, and saves it again as you play.

var _duel: Duel
## Null until you choose a game, and in most tests. Then nothing is saved.
var _slot: SaveSlot


func _init(duel: Duel) -> void:
	_duel = duel


## Goes on with a saved game. A new one starts from nothing, and only replaces the old save
## once something is saved, which is when the workshop opens.
func begin(slot: SaveSlot, is_new: bool) -> void:
	_slot = slot
	_duel.shop.unpack(Shop.new().pack())
	if slot and not is_new:
		slot.load_shop(_duel.shop)
	_duel.start_over()
	if slot and not is_new:
		_duel.player_plan = slot.load_cart_or(_duel.player_plan)


## Back to how it was last saved.
func reload() -> void:
	begin(_slot, false)


func save(plan: Array[PlannedPart]) -> void:
	if _slot:
		_slot.save_cart(plan)
		_slot.save_shop(_duel.shop)


## For leaving halfway. After a crash you keep the battered cart, or leaving would repair it.
func save_after(run: CrashRun) -> void:
	if run.phase in [CrashRun.Phase.CRASH, CrashRun.Phase.SCAVENGE, CrashRun.Phase.RESULT]:
		_duel.next_run(run)
		save(_duel.player_plan)


func save_shop() -> void:
	if _slot:
		_slot.save_shop(_duel.shop)
