class_name Fit
## Where vanity items go on each person. Everyone has about the same head, but the bones in the
## models aren't in the same place.
##
## When you add a person, run tools/make_art/measure_fit.gd and copy its line for them here.

## The middle between the eyes, seen from the head bone and from the chest bone.
const EYES := {
	"hank": Vector3(0, 0.11, -0.13), "june": Vector3(0, 0.109, -0.115),
	"otis": Vector3(0, 0.122, -0.134), "dolores": Vector3(0, 0.1, -0.103),
	"gus": Vector3(0, 0.094, -0.15), "mabel": Vector3(0, 0.111, -0.107),
}
const EYES_FROM_CHEST := {
	"hank": Vector3(0, 0.535, -0.165), "june": Vector3(0, 0.549, -0.138),
	"otis": Vector3(0, 0.58, -0.167), "dolores": Vector3(0, 0.519, -0.157),
	"gus": Vector3(0, 0.555, -0.174), "mabel": Vector3(0, 0.576, -0.128),
}
## How far back their clothes go from the chest bone.
const BACK := {"hank": 0.151, "june": 0.063, "otis": 0.106, "dolores": 0.051, "gus": 0.117, "mabel": 0.076}
## From the eyes to the middle of a hat's rim, and to the middle of a collar.
const RIM := Vector3(0, 0.055, 0.098)
const COLLAR := Vector3(0, -0.135, 0.085)
## From the eyes down to the shoulder blades.
const BLADES := 0.31
## Heads are a little longer than they are wide.
const LONG_HEAD := Vector3(1.0, 1.0, 1.14)


## The piece of the body it moves along with.
static func piece(slot: Vanity.Slot) -> String:
	return "head" if slot in [Vanity.Slot.HAT, Vanity.Slot.FACE] else "chest"


## Where it goes on that piece.
static func place(slot: Vanity.Slot, person: String) -> Transform3D:
	var eyes: Vector3 = EYES.get(person, EYES.hank)
	var from_chest: Vector3 = EYES_FROM_CHEST.get(person, EYES_FROM_CHEST.hank)
	match slot:
		Vanity.Slot.HAT:
			return Transform3D(Basis.from_scale(LONG_HEAD), eyes + RIM)
		Vanity.Slot.FACE:
			return Transform3D(Basis.IDENTITY, eyes)
		Vanity.Slot.NECK:
			return Transform3D(Basis.IDENTITY, from_chest + COLLAR)
	return Transform3D(Basis.IDENTITY, Vector3(0, from_chest.y - BLADES, BACK.get(person, BACK.hank)))
