class_name PersonModel
extends Node3D
## Someone's skin, hair and clothes on a skeleton, with one bone for each piece in BodyPlan.
## Starts out seated. Call pose() to move it, and take_off() to hide pieces.

const FILE := "res://players/people/%s.glb"
## Hidden pieces shrink to this size. Zero would break the math.
const GONE := 0.0001

var _plan: Dictionary
var _scale: float
var _bones: Skeleton3D
var _hidden: Array[String] = []
## Pieces that something else took the place of, such as a wooden leg.
var _replaced: Array[String] = []
var _hat: Node3D
var _weapon := ""
var _held: HeldWeapon


## `person` is a file name in players/people, without the ending.
func _init(person: String, body_scale: float) -> void:
	_plan = BodyPlan.make(body_scale)
	_scale = body_scale
	var scene: Node3D = load(FILE % person).instantiate()
	scene.scale = Vector3.ONE * body_scale
	scene.position = BodyPlan.PELVIS * body_scale
	add_child(scene)
	_bones = scene.find_children("*", "Skeleton3D", true, false)[0]


func add_to_head(thing: Node3D) -> void:
	add_to("head", thing)


func put_on_hat(hat: Node3D) -> void:
	_hat = add_to("head", hat)


func lose_hat() -> void:
	if _hat:
		_hat.visible = false


## Null when they have none.
func copy_hat() -> Node3D:
	return _hat.get_child(0).duplicate() if _hat else null


## Puts something else where a foot was. It hangs from the knee.
func replace_foot(foot: String, thing: Node3D) -> void:
	var leg: String = _plan[foot].to
	thing.position = (_plan[foot].pin - _joint(leg)) / _scale
	add_to(leg, thing)
	_replaced.append(foot)
	take_off([foot])


## Puts a weapon in their hand, by its name in fighting/weapons, or takes it away with "".
func hold(weapon: String) -> void:
	if weapon == _weapon:
		return
	if _held:
		_held.remove()
	_weapon = weapon
	_held = HeldWeapon.new(self, Weapon.find(weapon)) if weapon else null


## See HeldWeapon.show_on().
func show_weapon(piece: String) -> void:
	if _held:
		_held.show_on(piece)


## Shows a clean bone where a limb was. Returns it, so it can be removed again.
func add_stump(limb: String) -> Node3D:
	var from: String = _plan[limb].to
	var side := Vector3.RIGHT if limb.ends_with("r") else Vector3.LEFT
	var bone := BoneEnd.make(BoneEnd.SIZE)
	bone.position = (_plan[limb].pin - _joint(from)) / _scale
	bone.basis = Basis(Quaternion(Vector3.UP, side if limb.begins_with("arm") else Vector3(0, -1, -0.3).normalized()))
	return add_to(from, bone)


## Hangs something from a piece. Returns what holds it.
func add_to(piece: String, thing: Node3D) -> Node3D:
	var holder := BoneAttachment3D.new()
	holder.bone_name = piece
	holder.add_child(thing)
	_bones.add_child(holder)
	return holder


func take_off(pieces: Array) -> void:
	for piece: String in pieces:
		if piece not in _hidden:
			_hidden.append(piece)


func put_back(piece: String) -> void:
	_hidden.erase(piece)


func put_all_back() -> void:
	_hidden = _replaced.duplicate()


## True when no piece is showing.
func is_empty() -> bool:
	return _hidden.size() == _plan.size()


func sit() -> void:
	var places := {}
	for piece: String in _plan:
		places[piece] = Transform3D(Basis.IDENTITY, _plan[piece].at)
	pose(places)


## `places` says where each piece is, in this node's own space.
func pose(places: Dictionary) -> void:
	for piece: String in _plan:
		var bone := _bones.find_bone(piece)
		var place := _collapsed(piece, places) if piece in _hidden else _bone_place(piece, places[piece])
		place.origin = (place.origin - BodyPlan.PELVIS * _scale) / _scale
		_bones.set_bone_global_pose(bone, place)


## Where the bone goes so that it stays on its piece.
func _bone_place(piece: String, place: Transform3D) -> Transform3D:
	return place.translated_local(_joint(piece) - _plan[piece].at)


## A hidden piece shrinks into the joint it hung from.
func _collapsed(piece: String, places: Dictionary) -> Transform3D:
	var joint := piece
	while _plan[piece].has("to") and piece in _hidden:
		joint = piece
		piece = _plan[piece].to
	if piece in _hidden:
		# Nothing it hangs from is left, so it goes to the first piece that is.
		piece = _plan.keys().filter(func(p: String) -> bool: return p not in _hidden)[0]
		joint = piece
	var place: Transform3D = places[piece]
	return Transform3D(place.basis.scaled(Vector3.ONE * GONE), place * (_joint(joint) - _plan[piece].at))


func _joint(piece: String) -> Vector3:
	return _bones.get_bone_global_rest(_bones.find_bone(piece)).origin * _scale + BodyPlan.PELVIS * _scale
