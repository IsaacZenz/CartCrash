class_name Progress
extends RefCounted
## Puts a saved game into the Duel, and saves it again as you play.

var _duel: Duel
## Null until you choose a game, and in most tests. Then nothing is saved.
var _slot: SaveSlot
## A new game still has to forget how far the old one got.
var _is_new := false


func _init(duel: Duel) -> void:
	_duel = duel


## Goes on with a saved game. A new one starts from nothing, and only replaces the old save
## once something is saved, which is when the workshop opens.
func begin(slot: SaveSlot, is_new: bool) -> void:
	_slot = slot
	_is_new = is_new
	WardrobeFile.use_spare(TestGame.is_it(slot))
	_duel.shop.unpack(Shop.new().pack())
	if slot and not is_new:
		slot.load_shop(_duel.shop)
	_duel.start_over()
	if slot and not is_new:
		_duel.player_plan = slot.load_cart_or(_duel.player_plan)
		_duel.go_to(_after_a_break(slot.load_beaten()))
	_refill()


func is_test() -> bool:
	return TestGame.is_it(_slot)


## Back to how it was last saved. A test game ends at the menu, and so does
## a visit to a friend's.
func reload() -> void:
	begin(SaveSlot.new(SaveSlot.SOLO) if TestGame.is_it(_slot) else _slot, false)


func save(plan: Array[PlannedPart]) -> void:
	_refill()
	if _slot:
		_slot.save_cart(plan)
		_slot.save_shop(_duel.shop)
		if _is_new:
			save_journey()


## Only after a run, so opening and closing the game doesn't cost you anything.
func save_journey() -> void:
	if _slot:
		_slot.save_beaten(_duel.rivals_beaten)
		_is_new = false


## Quitting drops you to an easier rival, but never out of the place you reached.
func _after_a_break(beaten: int) -> int:
	return maxi(beaten - 1, Level.new(beaten).first_here())


## For leaving halfway. After a crash you keep the battered cart, or leaving would repair it.
func save_after(run: CrashRun) -> void:
	if run.phase in [CrashRun.Phase.CRASH, CrashRun.Phase.SCAVENGE, CrashRun.Phase.RESULT]:
		_duel.next_run(run)
		save_journey()
		save(_duel.player_plan)


func save_shop() -> void:
	_refill()
	if _slot:
		_slot.save_shop(_duel.shop)


func _refill() -> void:
	if TestGame.is_it(_slot):
		TestGame.fill(_duel.shop)
