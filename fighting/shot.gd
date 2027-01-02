class_name Shot
extends Node3D
## One thing in the air. It moves by plain sums, so it flies the same on every computer. Only the
## host decides whom it hits, see Shots.

const TUMBLE := 9.0

var kind: ShotKind
## The number of the walker it came from.
var by: int
var velocity: Vector3
## Still dangerous.
var is_live := true

var _ground: Ground
var _age := 0.0


func _init(name_of_kind: String, who: int, at: Vector3, how_fast: Vector3, ground: Ground) -> void:
	_ground = ground
	kind = ShotKind.find(name_of_kind)
	by = who
	velocity = how_fast
	position = at
	rotation.y = atan2(-velocity.x, -velocity.z)
	add_child(kind.look.build())


## Hits something. What stays around drops to the ground, and the rest is gone.
func end() -> void:
	is_live = false
	velocity = Vector3.ZERO
	visible = kind.stays


func _physics_process(delta: float) -> void:
	_age += delta
	var ground := _ground.height(position.x, position.z)
	if is_live and _age > kind.life and not kind.stays:
		end()
	elif kind.hugs_ground > 0.0:
		velocity.y = 0.0
		position += velocity * delta
		position.y = _ground.height(position.x, position.z) + kind.hugs_ground
	elif position.y > ground + 0.06:
		velocity.y -= maxf(kind.gravity, 0.0 if is_live else 9.8) * delta
		position += velocity * delta
		rotation.x -= TUMBLE * delta if kind.gravity > 0.0 else 0.0
	else:
		end()
		position.y = ground + 0.06
		rotation.x = 0.0
		set_physics_process(false)
