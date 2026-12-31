class_name Squeeze
## Makes big messages small. The bigger one is, the more pieces it travels in, and on a bad
## connection each lost piece holds up the whole message. Part names repeat, so carts and shops
## shrink a lot.

const MODE := FileAccess.COMPRESSION_DEFLATE
## Nothing the game says is bigger than this, in bytes.
const MOST := 1 << 20


static func pack(value: Variant) -> PackedByteArray:
	return var_to_bytes(value).compress(MODE)


## Returns null when this isn't something that pack() made.
static func unpack(packed: PackedByteArray) -> Variant:
	var bytes := packed.decompress_dynamic(MOST, MODE)
	return bytes_to_var(bytes) if bytes else null
