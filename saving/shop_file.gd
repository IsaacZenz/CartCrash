class_name ShopFile
## Keeps your materials and spare parts between sessions.

const PATH := "user://shop.save"


static func save(shop: Shop) -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_var(shop.pack())


## Starts from nothing when there is no save yet.
static func load_into(shop: Shop) -> void:
	shop.unpack(Shop.new().pack())
	if FileAccess.file_exists(PATH):
		shop.unpack(FileAccess.open(PATH, FileAccess.READ).get_var())
