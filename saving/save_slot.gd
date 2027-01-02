class_name SaveSlot
extends RefCounted
## One saved game: the cart, and what the team owns. Playing alone and hosting each have
## their own. A friend who joins saves nothing, because the host keeps the game.

const SOLO := "solo"
const HOSTED := "hosted"
## See TestGame.
const TEST := "test"
## Up to version 0.18 there was one save, in these files.
const OLD_CART := "user://cart.save"
const OLD_SHOP := "user://shop.save"

## Tests change this. See use_test_files().
static var folder := "user://saves/"

var kind: String


func _init(which: String) -> void:
	kind = which


## From here on nothing touches your real saves.
static func use_test_files() -> void:
	folder = "user://test_saves/"
	WardrobeFile.use_test_file()
	LessonBook.is_on = false
	TapeShelf.is_on = false


## Starts both games off with the save from before there were two. Only does something the
## first time. The old files stay, so an older version of the game still works.
static func adopt_old(cart_path := OLD_CART, shop_path := OLD_SHOP) -> void:
	if DirAccess.dir_exists_absolute(folder):
		return
	DirAccess.make_dir_recursive_absolute(folder)
	for which: String in [SOLO, HOSTED]:
		var slot := SaveSlot.new(which)
		if FileAccess.file_exists(cart_path):
			DirAccess.copy_absolute(cart_path, slot._cart_path())
		if FileAccess.file_exists(shop_path):
			DirAccess.copy_absolute(shop_path, slot._shop_path())


func exists() -> bool:
	return FileAccess.file_exists(_cart_path()) or FileAccess.file_exists(_shop_path())


## What is in it, in a few words.
func describe() -> String:
	var shop := Shop.new()
	load_shop(shop)
	var count := shop.unlocked.size()
	var where := Level.new(load_beaten()).place.title
	return where + ", $%d and %d unlocked %s" % [shop.pile.get("cash", 0), count, "part" if count == 1 else "parts"]


func save_cart(plan: Array[PlannedPart]) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	CartFile.save(plan, _cart_path())


func save_shop(shop: Shop) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	ShopFile.save(shop, _shop_path())


func load_cart_or(otherwise: Array[PlannedPart]) -> Array[PlannedPart]:
	return CartFile.load_or(otherwise, _cart_path())


func load_shop(shop: Shop) -> void:
	ShopFile.load_into(shop, _shop_path())


## How many rivals were beaten.
func save_beaten(beaten: int) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	var file := FileAccess.open(_journey_path(), FileAccess.WRITE)
	if file:
		file.store_string(str(beaten))


## 0 when it was saved before there were places.
func load_beaten() -> int:
	var path := _journey_path()
	return maxi(int(FileAccess.get_file_as_string(path)), 0) if FileAccess.file_exists(path) else 0


func _journey_path() -> String:
	return folder.path_join(kind + "_journey.save")


func _cart_path() -> String:
	return folder.path_join(kind + "_cart.save")


func _shop_path() -> String:
	return folder.path_join(kind + "_shop.save")
