class_name HomeAddress
## Finds the addresses that other computers in the same home can reach this one at.


static func list() -> Array[String]:
	var found: Array[String] = []
	for address in IP.get_local_addresses():
		if _is_home(address):
			found.append(address)
	return found


## What to tell the host about it.
static func invitation() -> String:
	var addresses := list()
	if addresses:
		return "Only for friends in your home, on the same network. They type: " + "  or  ".join(addresses)
	return "Only for friends in your home, but this computer doesn't seem to be on a home network."


static func _is_home(address: String) -> bool:
	if address.begins_with("192.168.") or address.begins_with("10."):
		return true
	var pieces := address.split(".")
	return pieces.size() == 4 and pieces[0] == "172" and int(pieces[1]) in range(16, 32)
