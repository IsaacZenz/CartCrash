class_name EditCheck
## Edits also come from friends' computers, so nothing about them is taken for granted. This only
## looks at their form. Blueprint decides whether they can be done.

const SHAPES := {
	"add": [TYPE_STRING, TYPE_STRING, TYPE_VECTOR3, TYPE_VECTOR3, TYPE_INT],
	"move": [TYPE_STRING, TYPE_INT, TYPE_VECTOR3, TYPE_VECTOR3, TYPE_INT],
	"remove": [TYPE_STRING, TYPE_INT],
	"sell": [TYPE_STRING, TYPE_INT],
	"sell_all": [TYPE_STRING, TYPE_STRING],
	"unlock": [TYPE_STRING, TYPE_STRING],
	"buy_gear": [TYPE_STRING, TYPE_STRING, TYPE_STRING],
	"sell_gear": [TYPE_STRING, TYPE_STRING],
	"take": [TYPE_STRING, TYPE_STRING],
	"undo": [TYPE_STRING],
}


## Where an "add" or "move" wants the part.
static func place(edit: Array) -> Transform3D:
	return Transform3D(Basis.from_euler(edit[3]), edit[2])


static func makes_sense(edit: Array) -> bool:
	if edit.is_empty() or edit[0] is not String or not SHAPES.has(edit[0]):
		return false
	var shape: Array = SHAPES[edit[0]]
	if edit.size() != shape.size():
		return false
	for i in edit.size():
		if typeof(edit[i]) != shape[i]:
			return false
		if edit[i] is Vector3 and not edit[i].is_finite():
			return false
	return true
