class_name PartLook
## Every model script in this folder starts from this one and has its own build().
## To add a new look, copy plain.gd, change build(), and pick it in the part's data file.


static func build(_size: Vector3, _color: Color) -> Node3D:
	return Node3D.new()
