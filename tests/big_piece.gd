class_name BigPiece
## A perfect fridge for tests on foot, as if it broke off a cart.


static func drop(run: CrashRun, at: Vector3) -> Loot:
	var chunk := Debris.new()
	var fridge := PlannedPart.from_rows([["fridge", Vector3.ZERO, 0]])[0]
	var part := CartPart.new(fridge, "red", Color.WHITE, run.context.crew)
	chunk.add_part(part, Transform3D.IDENTITY)
	run.add_child(chunk)
	chunk.release(Vector3.ZERO, Vector3.ZERO)
	# This part was never on a cart, so nothing else cleans it up.
	part.visual.free()
	part.shape.free()
	chunk.global_position = at + Vector3.UP
	chunk.make_perfect()
	var loot := Loot.new(Loot.Kind.BIG, [chunk], {"metal": 6}, "perfect fridge")
	loot.perfect = "fridge"
	run.scavenge.loot.all.append(loot)
	return loot
