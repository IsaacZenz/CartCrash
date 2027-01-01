class_name PointerArrow
extends Control
## A bouncing arrow above something in the world. When that is out of sight, the arrow sits at the
## edge of the screen and points the way.

const SHAPE: Array[Vector2] = [
	Vector2(0, 0), Vector2(-24, -28), Vector2(-10, -28), Vector2(-10, -58), Vector2(10, -58), Vector2(10, -28),
	Vector2(24, -28)]
## Room for the whole arrow at the edges, and for the signs in the corners.
const EDGE := 90.0
const BOUNCE := 9.0
const PACE := 6.0

## It stays below the sign at the top of the screen.
var highest := 0.0

var _spot := Vector3.INF
var _clock := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func point_at(spot: Vector3) -> void:
	_spot = spot


func _process(delta: float) -> void:
	_clock += delta
	var camera := get_viewport().get_camera_3d()
	visible = _spot.is_finite() and camera != null
	if not visible:
		return
	var root: SignRoot = get_parent()
	var local := camera.global_transform.affine_inverse() * _spot
	var at := camera.unproject_position(_spot) / root.scale if local.z < -camera.near else Vector2.INF
	var inside := Rect2(Vector2.ZERO, root.size).grow(-EDGE)
	rotation = 0.0
	if at.y < inside.position.y and at.y > 0.0:
		at.y = inside.position.y
	if not inside.has_point(at):
		# Which way to turn your head: left or right, and up or down a little.
		var way := Vector2(local.x, -local.y).normalized()
		way = way if way else Vector2.RIGHT
		at = _edge_of(inside, way)
		rotation = way.angle() - PI / 2.0
	elif at.y < highest:
		at.y = highest
	position = at - Vector2.DOWN.rotated(rotation) * (BOUNCE * absf(sin(_clock * PACE)))


## Where a line from the middle leaves the box.
func _edge_of(box: Rect2, way: Vector2) -> Vector2:
	var half := box.size / 2.0
	var far := minf(half.x / maxf(absf(way.x), 0.001), half.y / maxf(absf(way.y), 0.001))
	return box.get_center() + way * far


func _draw() -> void:
	var line := PackedVector2Array(SHAPE + ([SHAPE[0], SHAPE[1]] as Array[Vector2]))
	draw_polyline(line, SignLook.DARK, 9.0, true)
	draw_colored_polygon(PackedVector2Array(SHAPE), SignLook.MIDDLING)
	draw_polyline(line, SignLook.PAPER, 2.5, true)
