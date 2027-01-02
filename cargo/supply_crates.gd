class_name SupplyCrates
extends CargoLoad
## In a versus match neither cart carries loose scrap. Instead containers stand beside the road where the
## carts meet, the same for both teams, and the crash makes all of them burst.

## Where they stand on one side, as x and z. On the other side it is the same, turned around.
const PLACES: Array[Vector2] = [Vector2(-4.6, 2.2), Vector2(-5.2, 5.0), Vector2(-4.4, 8.4), Vector2(4.8, 3.6)]
const VIOLENCE := 9.0


func _init(run: CrashRun, random_seed: int) -> void:
	super(run.blue, 0, random_seed)
	# It belongs to the blue cart only to be cleaned up with it, and doesn't ride along.
	top_level = true
	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed
	for place in PLACES:
		var kind := rng.randi() % Container3D.KINDS
		for side: float in [1.0, -1.0]:
			var container := Container3D.new(kind, 0)
			container.position = run.context.ground.on_ground(place.x * side, place.y * side)
			container.scale = Vector3.ONE * 1.6
			add_child(container)
			_containers.append(container)
	_loaded = _containers.duplicate()
	run.crash_started.connect(_on_crash_started)


func _on_crash_started(_at: Vector3) -> void:
	if not decides:
		return
	while _containers:
		_open.call_deferred(_containers.pop_back(), VIOLENCE)


## Only a crash between the two carts counts.
func _on_crashed(_at: Vector3, _strength: float) -> void:
	pass


func _physics_process(_delta: float) -> void:
	pass


func _speed() -> Vector3:
	return Vector3.ZERO
