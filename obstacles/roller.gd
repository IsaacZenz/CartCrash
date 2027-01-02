class_name Roller
extends Obstacle
## Waits up on the bank, and rolls down across the road when a cart comes.

const ASIDE := 8.0

var _way := 1.0
var _is_loose := false


func wait(z: float, to: float) -> void:
	_way = to
	var x := _ground.road_x(z) - _way * (Ground.TRACK + ASIDE)
	position = _ground.on_ground(x, z) + Vector3.UP * def.size.y / 2.0


func step(delta: float, gap: float) -> void:
	_since_hit += delta
	_block_again(gap)
	if not _is_loose and gap < def.notices:
		_is_loose = true
		freeze = false
		linear_velocity = Vector3(_way * def.speed, 0, 0)
