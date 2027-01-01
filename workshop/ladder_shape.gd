class_name LadderShape
## The measures of the rolling ladder, its model and what is solid about it. The steps go up
## towards its front, -Z. Zero is on the ground, in the middle.

const WIDE := 0.96
## Half its length.
const HALF := 1.05
## How high you stand on top. Your feet are then above the seats of most carts.
const TOP := 1.75
const STEPS := 7
## Where the top starts, and the steps end.
const EDGE := -0.38
## How deep one step is.
const TREAD := (HALF - EDGE) / (STEPS - 1)
const RAIL := 0.9
const THIN := 0.036
const WHEEL := 0.09

const YELLOW := Color("e8b21c")
const STEEL := Color("565c61")
const RUBBER := Color("26282a")
const WARNING := "MAX 1 GENIUS\nAT A TIME"


static func build() -> Node3D:
	var model := Node3D.new()
	for i in STEPS - 1:
		var at := Vector3(0, TOP / STEPS * (i + 1) - 0.02, HALF - TREAD * (i + 0.5))
		model.add_child(Meshes.box(Vector3(WIDE - 0.08, 0.04, TREAD + 0.03), STEEL, at, "metal"))
	var deep := HALF + EDGE
	model.add_child(Meshes.box(Vector3(WIDE, 0.05, deep), STEEL, Vector3(0, TOP - 0.025, -HALF + deep / 2.0), "metal"))
	for side: float in [-0.5, 0.5]:
		_add_side(model, side * (WIDE - THIN))
	for high: float in [RAIL, RAIL / 2.0]:
		_add_bar(model, Vector3(-WIDE / 2.0, TOP + high, -HALF + THIN), Vector3(WIDE / 2.0, TOP + high, -HALF + THIN))
	_add_bar(model, Vector3(-WIDE / 2.0, 0.2, -HALF + THIN), Vector3(WIDE / 2.0, 0.2, -HALF + THIN))
	var sign_words := Label3D.new()
	sign_words.text = WARNING
	sign_words.font_size = 48
	sign_words.pixel_size = 0.0022
	sign_words.outline_size = 10
	sign_words.position = Vector3(0, TOP + RAIL * 0.72, -HALF + THIN * 2.0)
	model.add_child(sign_words)
	return model


## You walk up a smooth ramp over the steps, because people here can't step up.
static func solids() -> Array[CollisionShape3D]:
	var half := WIDE / 2.0
	var foot := HALF + 0.1
	var found: Array[CollisionShape3D] = [
		_prism([Vector2(foot, 0), Vector2(EDGE, TOP), Vector2(-HALF, TOP), Vector2(-HALF, 0)], -half, half),
		_prism([Vector2(-HALF, TOP), Vector2(-HALF, TOP + RAIL), Vector2(-HALF + THIN, TOP + RAIL),
			Vector2(-HALF + THIN, TOP)], -half, half),
	]
	for from: float in [-half, half - THIN]:
		found.append(_prism([Vector2(HALF, 0), Vector2(HALF, RAIL), Vector2(EDGE, TOP + RAIL),
			Vector2(-HALF, TOP + RAIL), Vector2(-HALF, 0)], from, from + THIN))
	return found


static func _add_side(model: Node3D, x: float) -> void:
	var foot := TOP / STEPS
	# The beam under the steps, the handrail over them, and the rails on top.
	_add_bar(model, Vector3(x, foot - 0.06, HALF - 0.04), Vector3(x, TOP - 0.05, EDGE))
	_add_bar(model, Vector3(x, foot + RAIL - 0.1, HALF - 0.04), Vector3(x, TOP + RAIL, EDGE))
	_add_bar(model, Vector3(x, TOP + RAIL, EDGE), Vector3(x, TOP + RAIL, -HALF + THIN))
	_add_bar(model, Vector3(x, TOP + RAIL / 2.0, EDGE), Vector3(x, TOP + RAIL / 2.0, -HALF + THIN))
	_add_bar(model, Vector3(x, WHEEL, HALF - 0.04), Vector3(x, foot + RAIL - 0.1, HALF - 0.04))
	_add_bar(model, Vector3(x, WHEEL, EDGE), Vector3(x, TOP + RAIL, EDGE))
	_add_bar(model, Vector3(x, WHEEL, -HALF + THIN), Vector3(x, TOP + RAIL, -HALF + THIN))
	_add_bar(model, Vector3(x, 0.2, HALF - 0.04), Vector3(x, 0.2, -HALF + THIN))
	_add_bar(model, Vector3(x, 0.2, HALF - 0.04), Vector3(x, TOP - 0.1, -HALF + THIN))
	for z: float in [HALF - 0.04, -HALF + THIN]:
		var wheel := Meshes.cylinder(WHEEL, 0.06, RUBBER, Vector3(x, WHEEL, z), -1.0, "rubber")
		wheel.rotation.z = PI / 2.0
		model.add_child(wheel)


static func _add_bar(model: Node3D, from: Vector3, to: Vector3) -> void:
	var bar := Meshes.box(Vector3(THIN, THIN, from.distance_to(to) + THIN), YELLOW, (from + to) / 2.0, "paint")
	var along := (to - from).normalized()
	bar.basis = Basis.looking_at(along, Vector3.RIGHT if absf(along.y) > 0.9 else Vector3.UP)
	model.add_child(bar)


## A flat outline, seen from the side as (z, y), made thick from `left` to `right`.
static func _prism(outline: Array[Vector2], left: float, right: float) -> CollisionShape3D:
	var points := PackedVector3Array()
	for spot in outline:
		points.append(Vector3(left, spot.y, spot.x))
		points.append(Vector3(right, spot.y, spot.x))
	var solid := CollisionShape3D.new()
	solid.shape = ConvexPolygonShape3D.new()
	solid.shape.points = points
	return solid
