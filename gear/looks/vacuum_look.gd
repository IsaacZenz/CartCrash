class_name VacuumLook
extends GearLook
## An old vacuum cleaner worn as a backpack, with a clear tank on top and a hose to the hand.

const BODY := Color("3f8f6b")
const DARK := Color("2a2d30")
const CHROME := Color("c9ced2")
## The middle of the tank, from the waist.
const BACK := Vector3(0, 0.2, 0.22)


static func show() -> Node3D:
	var root := Node3D.new()
	var pack := _pack()
	pack.position = Vector3(0, 0.04, -0.2)
	root.add_child(pack)
	var wand := _wand()
	wand.position = Vector3(0.24, 0.42, 0.12)
	wand.rotation.x = -0.75
	root.add_child(wand)
	return root


static func wear(model: PersonModel) -> void:
	put(model, "chest", _pack())
	var held := _wand()
	held.name = "HeldWand"
	put(model, "hand_r", held)
	var stowed := _wand()
	stowed.name = "StowedWand"
	stowed.position = Vector3(-0.16, 0.5, 0.2)
	stowed.rotation = Vector3(-PI / 2.0 + 0.35, 0, 0.25)
	stowed.visible = false
	put(model, "chest", stowed)


## Puts the tube on their back, or in their hand again.
static func stow(model: PersonModel, is_stowed: bool) -> void:
	for wand: String in ["HeldWand", "StowedWand"]:
		var node: Node3D = model.find_child(wand, true, false)
		if node:
			node.visible = (wand == "StowedWand") == is_stowed


## Where the next thing in the tank goes, measured from the middle of the chest.
static func slot(number: int) -> Transform3D:
	var side := -1.0 if number % 2 == 0 else 1.0
	var turn := Basis.from_euler(Vector3(0.3 * side, 0.9 * number, 1.35 + 0.15 * side))
	return Transform3D(turn, Vector3(0.055 * side, 0.29 + 0.07 * (number >> 1), 0.23 + 0.05 * (number >> 1)))


static func _pack() -> Node3D:
	var root := Node3D.new()
	root.add_child(Meshes.cylinder(0.14, 0.24, BODY, BACK + Vector3(0, -0.06, 0), 0.15, "paint"))
	root.add_child(Meshes.cylinder(0.12, 0.05, DARK, BACK + Vector3(0, -0.2, 0), 0.14, "rubber"))
	root.add_child(Meshes.ring(0.165, 0.03, CHROME, BACK + Vector3(0, 0.07, 0), "metal"))
	for i in 8:
		# A cage instead of glass, so you can see what is in it.
		var way := Vector3(0.145, 0, 0).rotated(Vector3.UP, TAU * i / 8.0)
		root.add_child(bar(BACK + way + Vector3(0, 0.07, 0), BACK + way + Vector3(0, 0.2, 0), 0.007, CHROME, "metal"))
	root.add_child(Meshes.ring(0.16, 0.02, CHROME, BACK + Vector3(0, 0.2, 0), "metal"))
	for side: float in [-1.0, 1.0]:
		root.add_child(bar(Vector3(side * 0.12, 0.42, 0.13), Vector3(side * 0.13, 0.4, -0.14), 0.016, DARK, "rubber"))
		root.add_child(bar(Vector3(side * 0.13, 0.4, -0.14), Vector3(side * 0.15, 0.08, -0.13), 0.016, DARK, "rubber"))
	var hose := [Vector3(0.13, 0.1, 0.24), Vector3(0.25, 0.04, 0.2), Vector3(0.29, 0.03, 0.06), Vector3(0.24, 0.08, -0.06)]
	for i in 3:
		root.add_child(bar(hose[i], hose[i + 1], 0.024, DARK, "rubber"))
		root.add_child(Meshes.ball(0.024, DARK, hose[i + 1], "rubber"))
	return root


## The tube with the wide mouth, held in the fist and pointing ahead.
static func _wand() -> Node3D:
	var root := Node3D.new()
	root.add_child(bar(Vector3(0, 0, 0.02), Vector3(0, 0, -0.3), 0.022, DARK, "rubber"))
	root.add_child(bar(Vector3(0, 0, -0.3), Vector3(0, -0.28, -0.78), 0.019, CHROME, "metal"))
	var mouth := Meshes.box(Vector3(0.26, 0.05, 0.1), BODY, Vector3(0, -0.3, -0.81), "paint", 0.02)
	mouth.rotation.x = 0.5
	root.add_child(mouth)
	return root
