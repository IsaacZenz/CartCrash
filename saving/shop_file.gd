class_name ShopFile
## Writes what the team owns to a file and reads it back. SaveSlot knows which file.


static func save(shop: Shop, path: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_var(shop.pack())


## Starts from nothing when there is no save yet.
static func load_into(shop: Shop, path: String) -> void:
	shop.unpack(Shop.new().pack())
	if FileAccess.file_exists(path):
		shop.unpack(FileAccess.open(path, FileAccess.READ).get_var())
