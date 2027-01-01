class_name SaveTest
extends Node
## Checks New Game and Continue: two saved games that don't mix, nothing erased without
## asking, and the save from before there were two.
## godot --headless --fixed-fps 60 -- --saves

const FOLDER := "user://test_saves/saves/"

var _game: Node
var _failed := 0


static func from_command_line(game: Node) -> SaveTest:
	return SaveTest.new(game) if "--saves" in OS.get_cmdline_user_args() else null


func _init(game: Node) -> void:
	_game = game


func follow(_run: CrashRun) -> void:
	pass


func _ready() -> void:
	SaveSlot.folder = FOLDER
	WardrobeFile.use_test_file("user://test_wardrobe_saves.save")
	_clean()
	# Lets the game finish starting.
	await get_tree().process_frame
	_game.go_home()
	_check_new_games()
	_check_continue()
	_check_asking()
	await _check_dents()
	_check_test_game()
	_check_old_save()
	_clean()
	print("SAVES " + ("%d checks failed" % _failed if _failed else "all good"))
	get_tree().quit(mini(_failed, 1))


func _check_new_games() -> void:
	_open(SaveSlot.SOLO)
	_expect(_saves()._continue.disabled, "there is nothing to continue at first")
	_saves()._new.pressed.emit()
	_expect(_game.door.picker.visible, "New Game goes on to choosing a person")
	_expect(not SaveSlot.new(SaveSlot.SOLO).exists(), "and saves nothing yet")
	_enter()
	_expect(SaveSlot.new(SaveSlot.SOLO).exists(), "but it does in the workshop")
	_expect(not SaveSlot.new(SaveSlot.HOSTED).exists(), "hosting has its own save")
	_earn(500)
	_game._on_exit()


func _check_continue() -> void:
	_open(SaveSlot.HOSTED)
	_saves()._new.pressed.emit()
	_expect(_cash() == Shop.START.cash, "a new game for hosting starts from nothing")
	_expect(_game.online.connection.is_hosting(), "and friends can join")
	_enter()
	_game._on_exit()
	_expect(not _game.online.connection.is_hosting(), "going back to the menu stops hosting")
	_open(SaveSlot.SOLO)
	_expect("$%d" % (Shop.START.cash + 500) in _saves()._about.text, "the menu says what you saved")
	_saves()._continue.pressed.emit()
	_expect(_cash() == Shop.START.cash + 500, "Continue brings it back")
	_expect(not _game.online.connection.is_hosting(), "without hosting")
	_enter()
	_game._on_exit()


func _check_asking() -> void:
	_open(SaveSlot.SOLO)
	_saves()._new.pressed.emit()
	_expect(not _game.door.picker.visible and _saves()._erase.visible, "New Game asks first")
	_saves()._keep.pressed.emit()
	_expect(_saves()._continue.visible and not _saves()._erase.visible, "you can keep your save")
	_saves()._new.pressed.emit()
	_saves()._erase.pressed.emit()
	_game.door.picker.back_pressed.emit()
	_open(SaveSlot.SOLO)
	_saves()._continue.pressed.emit()
	_expect(_cash() == Shop.START.cash + 500, "turning back at the last moment keeps it too")
	_game.door.picker.back_pressed.emit()
	_open(SaveSlot.SOLO)
	_saves()._new.pressed.emit()
	_saves()._erase.pressed.emit()
	_enter()
	_game._on_exit()
	_open(SaveSlot.SOLO)
	_expect("$%d " % Shop.START.cash in _saves()._about.text, "a new game takes its place")
	_saves().go_back()


## Leaving after a crash may not repair the cart.
func _check_dents() -> void:
	_open(SaveSlot.SOLO)
	_saves()._continue.pressed.emit()
	_enter()
	_game.build.finish()
	_game.start_ride()
	await get_tree().physics_frame
	_game.run.player.parts[0].health = 0.5
	_game.run.start_scavenge()
	_game._on_exit()
	var health: float = _game.duel.player_plan[0].health
	_expect(is_equal_approx(health, 0.5 + PatchUp.REPAIR), "leaving repairs no more than the usual bit")


func _check_test_game() -> void:
	Wardrobe.mine.unpack({tokens = 2, owned = ["bowler"]})
	WardrobeFile.save(Wardrobe.mine)
	var real := SaveSlot.new(SaveSlot.SOLO).describe()
	_open(SaveSlot.TEST)
	_saves()._new.pressed.emit()
	_enter()
	var shop: Shop = _game.duel.shop
	_expect(shop.pile.values().min() == TestGame.PLENTY, "a test game has plenty of everything")
	_expect(PartLibrary.for_building().all(shop.is_unlocked), "and every part")
	_game.build.workshop.edit_wanted.emit(["buy_gear", "vacuum", "june"])
	_expect(shop.gear.has("june") and _cash() == TestGame.PLENTY, "buying something costs nothing")
	_expect(not _game.door.panel._host.visible, "friends stay out of it")
	Wardrobe.mine.play(RandomNumberGenerator.new())
	_expect(Wardrobe.mine.tokens >= TestGame.PLENTY - 1, "there are plenty of tokens too")
	_game._on_exit()
	_expect(Wardrobe.mine.tokens == 2 and Wardrobe.mine.owned.keys() == ["bowler"], "your real wardrobe is back")
	_expect(_cash() != TestGame.PLENTY and _game.door.panel._host.visible, "and so is your real game")
	_expect(SaveSlot.new(SaveSlot.SOLO).describe() == real, "which didn't change")
	_open(SaveSlot.TEST)
	_saves()._continue.pressed.emit()
	_expect(_game.duel.shop.gear.has("june"), "a test game can go on later")
	_game.door.picker.back_pressed.emit()


func _check_old_save() -> void:
	var old_cart := FOLDER + "old_cart.save"
	var old_shop := FOLDER + "old_shop.save"
	var shop := Shop.new()
	shop.pile.cash = 77
	ShopFile.save(shop, old_shop)
	CartFile.save(StarterCarts.plan("Box"), old_cart)
	SaveSlot.adopt_old(old_cart, old_shop)
	_expect(not "$77" in SaveSlot.new(SaveSlot.SOLO).describe(), "an old save never replaces a new one")
	SaveSlot.folder = FOLDER + "first_time/"
	SaveSlot.adopt_old(old_cart, old_shop)
	for kind: String in [SaveSlot.SOLO, SaveSlot.HOSTED]:
		var slot := SaveSlot.new(kind)
		_expect(slot.exists() and "$77" in slot.describe(), "the old save carries on in " + kind)
	SaveSlot.folder = FOLDER


func _saves() -> SaveMenu:
	return _game.door.menu._saves


func _open(kind: String) -> void:
	_game.door.menu._open_saves(kind)


func _enter() -> void:
	_game.door.pick("june")


func _earn(cash: int) -> void:
	_game.duel.shop.earn({"cash": cash}, "")
	_game.progress.save_shop()


func _cash() -> int:
	return _game.duel.shop.pile.cash


## Removes only what this test saved.
func _clean() -> void:
	for folder: String in [FOLDER + "first_time/", FOLDER]:
		if DirAccess.dir_exists_absolute(folder):
			for file in DirAccess.get_files_at(folder):
				DirAccess.remove_absolute(folder + file)
			DirAccess.remove_absolute(folder)


func _expect(is_right: bool, what: String) -> void:
	if not is_right:
		_failed += 1
		print("FAILED ", what)
