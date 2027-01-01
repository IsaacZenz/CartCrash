class_name PosePacket
## Squeezes poses into small packets. Each packet starts with the host's time and the run it
## belongs to, then has 22 bytes for each thing: number, position and turn.

const HEADER := 5
const EACH := 22
## Keeps a packet under 1024 bytes, so that it travels in one piece. Bigger ones may get lost between homes.
const MOST_EACH := 45


## `poses` is {number: Transform3D}. Returns one or more packets.
static func pack(time: int, run_id: int, poses: Dictionary) -> Array[PackedByteArray]:
	var packets: Array[PackedByteArray] = []
	var numbers := poses.keys()
	for start in range(0, maxi(numbers.size(), 1), MOST_EACH):
		var group := numbers.slice(start, start + MOST_EACH)
		var packet := PackedByteArray()
		packet.resize(HEADER + EACH * group.size())
		packet.encode_u32(0, time)
		packet.encode_u8(4, run_id)
		for i in group.size():
			_pack_one(packet, HEADER + EACH * i, group[i], poses[group[i]])
		packets.append(packet)
	return packets


static func time_of(packet: PackedByteArray) -> int:
	return packet.decode_u32(0)


static func run_of(packet: PackedByteArray) -> int:
	return packet.decode_u8(4)


## Returns {number: [position, turn]}.
static func unpack(packet: PackedByteArray) -> Dictionary:
	var poses := {}
	for from in range(HEADER, packet.size() - EACH + 1, EACH):
		var at := Vector3(packet.decode_float(from + 2), packet.decode_float(from + 6), packet.decode_float(from + 10))
		var turn := Quaternion(
			packet.decode_s16(from + 14), packet.decode_s16(from + 16),
			packet.decode_s16(from + 18), packet.decode_s16(from + 20))
		if turn.length_squared() > 0.0:
			poses[packet.decode_u16(from)] = [at, turn.normalized()]
	return poses


static func _pack_one(packet: PackedByteArray, from: int, number: int, pose: Transform3D) -> void:
	packet.encode_u16(from, number)
	for axis in 3:
		packet.encode_float(from + 2 + axis * 4, pose.origin[axis])
	var turn := pose.basis.get_rotation_quaternion()
	var sides := [turn.x, turn.y, turn.z, turn.w]
	for side in 4:
		packet.encode_s16(from + 14 + side * 2, roundi(sides[side] * 32767.0))
