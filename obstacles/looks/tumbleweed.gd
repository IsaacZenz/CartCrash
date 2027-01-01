extends Node3D
## A ball of dry twigs.

const TWIG := Color("a07a45")


func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var ball := Node3D.new()
	for i in 34:
		var twig := TWIG.darkened(rng.randf() * 0.35)
		var ring := Meshes.ring(rng.randf_range(0.3, 0.45), 0.014, twig, Vector3.ZERO, "bark")
		ring.basis = Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, 0))
		ring.position = Vector3(rng.randf_range(-0.08, 0.08), rng.randf_range(-0.08, 0.08), rng.randf_range(-0.08, 0.08))
		ball.add_child(ring)
	var baked := MeshInstance3D.new()
	baked.mesh = Bake.mesh(ball)
	add_child(baked)
