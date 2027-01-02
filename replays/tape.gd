class_name Tape
extends RefCounted
## One recorded run: what a friend's computer would have heard about it. TapePlayer plays it again.

## Poses that came before the start are only kept this far back. Someone may build for a long time.
const MOST_BEFORE := 30
const MODE := FileAccess.COMPRESSION_ZSTD
## No recording is bigger than this, in bytes.
const MOST := 1 << 28
const SIZE := 4

## What the list of replays needs to know: "game" (its version), "when", "title", "result", "length" in
## milliseconds, and the "team" and "seat" of whoever recorded it.
var about := {}
## See RunCodec.
var message := {}
## What every player wore, by name. See Outfits.
var outfits := {}
## See Happenings. The times are on the clock of whoever wrote them down.
var happenings := []
## See PosePacket.
var packets: Array[PackedByteArray] = []
## When the ride started, or -1.
var start := -1


static func version_now() -> String:
	return ProjectSettings.get_setting("application/config/version")


func add_happenings(list: Array) -> void:
	happenings.append_array(list)
	for happening: Array in list:
		if start < 0 and happening[1] == RunEvents.GO:
			start = happening[0]


func add_poses(packet: PackedByteArray) -> void:
	packets.append(packet)
	if start < 0 and packets.size() > MOST_BEFORE:
		packets.pop_front()


## Another version of the game has other parts, hills and happenings, so it would show something wrong.
static func is_playable(facts: Dictionary) -> bool:
	return facts.get("game") == version_now()


## Starts with its size, which has to be known to unpack it.
func pack() -> PackedByteArray:
	var bytes := var_to_bytes([message, outfits, happenings, packets, start])
	var packed := PackedByteArray()
	packed.resize(SIZE)
	packed.encode_u32(0, bytes.size())
	return packed + bytes.compress(MODE)


## Null when `packed` isn't a whole recording.
static func unpack(facts: Dictionary, packed: PackedByteArray) -> Tape:
	var size := packed.decode_u32(0) if packed.size() > SIZE else 0
	var bytes := packed.slice(SIZE).decompress(size, MODE) if size > 0 and size < MOST else PackedByteArray()
	var all: Variant = bytes_to_var(bytes) if bytes else null
	if all is not Array or all.size() != 5:
		return null
	var tape := Tape.new()
	tape.about = facts
	tape.message = all[0]
	tape.outfits = all[1]
	tape.happenings = all[2]
	tape.packets.assign(all[3])
	tape.start = all[4]
	return tape
