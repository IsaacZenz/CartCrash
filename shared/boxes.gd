class_name Boxes
## Sums about turned boxes. `half` is half the size of one.


## Whether two boxes touch: they don't if some direction separates them.
static func overlap(a: Transform3D, a_half: Vector3, b: Transform3D, b_half: Vector3) -> bool:
	var between := b.origin - a.origin
	if between.length() > a_half.length() + b_half.length():
		return false
	var directions: Array[Vector3] = [a.basis.x, a.basis.y, a.basis.z, b.basis.x, b.basis.y, b.basis.z]
	for i in 3:
		for j in 3:
			directions.append(a.basis[i].cross(b.basis[j]))
	for direction in directions:
		if direction.length_squared() < 0.001:
			continue
		if absf(between.dot(direction)) > _reach(a.basis, a_half, direction) + _reach(b.basis, b_half, direction):
			return false
	return true


static func _reach(basis: Basis, half: Vector3, direction: Vector3) -> float:
	return (absf(basis.x.dot(direction)) * half.x + absf(basis.y.dot(direction)) * half.y
		+ absf(basis.z.dot(direction)) * half.z)
