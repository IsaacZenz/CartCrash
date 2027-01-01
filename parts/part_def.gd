class_name PartDef
extends Resource
## One kind of part. Each file in parts/data is one of these, and can be edited in Godot.

enum Role { STRUCTURE, WHEEL, RIDER }
## Where it is listed in the workshop. NONE keeps it out.
enum Family {
	NONE, BUILDING, WHEELS, SEATS, BUMPERS, WEAPONS, ARMOR, BALANCE, JUNK, STEERING, BASES, BOOSTERS, SWIVELS }

@export var role := Role.STRUCTURE
## Metres.
@export var size := Vector3.ONE
## Kilograms.
@export var mass := 10.0
## How hard a push its join holds without wearing, in kg*m/s.
@export var strength := 300.0
@export var color := Color.WHITE
## What it is made of: a name from shared/finishes.gd.
@export var finish := "plain"
## The script in parts/looks that builds the model.
@export var look: Script
## The free part that replaces this one when a cart can't roll without it.
@export var basic_version := ""
## Decks stay straight when hit. Everything else gets knocked crooked.
@export var stays_straight := false
## Painted in the owner's color instead of its own.
@export var uses_trim_color := false

## What it costs at the stand, such as {"wood": 4}. Nothing means it is free.
@export var cost: Dictionary[String, int] = {}

@export_group("Unlocking")
## Cash it takes to unlock this at the stand. 0 means it was never locked.
@export var unlock_price := 0
## The part you have to unlock first. This is what makes the branches in the shop.
@export var comes_after := ""

@export_group("Building")
@export var family := Family.NONE
## Shown in the workshop. Left empty, the file name is used.
@export var title := ""
## One short line for the workshop.
@export var about := ""
## Points straight away from whatever it is stuck to, like a spike.
@export var points_out := false
@export var is_seat := false

@export_group("Seats")
## Only for seats: how many times harder a jolt it takes to throw out whoever sits on it. 1 is a
## metal pail.
@export var keeps_in := 1.0
## Strapped in, so nobody drops out when the cart rolls over.
@export var has_belt := false
## How far down in it people sit, in metres. For a hatch.
@export var sits_deep := 0.0

@export_group("Weapons")
## How many times harder it wears down what it hits.
@export var sharpness := 1.0
## How fast it wears down what it leans against, in kg*m/s per second. For saws and other things
## that keep turning.
@export var cuts := 0.0
## Swung on a swivel platform, it chops through what it can break and goes on. This is how much it can
## break for each m/s of the swing, compared to the `strength` of parts.
@export var chops := 0.0
## Stuck on a wheel, it goes around with it.
@export var turns_with_wheel := false
## Only goes on the outside of a wheel.
@export var only_on_wheels := false

@export_group("Bases")
## Only for cart bases: how many kilograms you can stick on. People don't count.
@export var holds := 0.0
## How many times as long the base and what is on it lasts. A stronger base wouldn't do that: it
## would give way less, and pass a harder hit on to everything else.
@export var toughness := 1.0

@export_group("Swivels")
## Only for swivel platforms: how many kilograms may stand on it. People and the control panel
## don't count. What is stuck to it turns with it.
@export var swivel_holds := 0.0

@export_group("Big weapons")
## Only goes on a swivel platform, or on something that stands on one.
@export var only_on_swivels := false
## What it fires: a name from guns/data. Whoever sits on its platform does the firing.
@export var shot := ""
## Where a shot comes out, or the chain of a wrecking ball starts, from the middle of the part.
@export var muzzle := Vector3.ZERO
## Only for cranes: how long that chain is, in metres.
@export var ball_rope := 0.0

@export_group("Wheels")
@export var grip := 1.0
@export var wobble := 0.0
## How well it follows the steering wheel. 1 is an ordinary tire.
@export var turning := 1.0

@export_group("Steering")
## For steering wheels and road wheels: 0 is sloppy, late and pulls aside. 1 is precise.
@export_range(0.0, 1.0) var steadiness := 0.8
## Only for steering wheels: how much say the driver has over where the cart goes. 1 is full
## control. The front wheels' `turning` counts too.
@export_range(0.0, 1.0) var steering := 0.0

@export_group("Triggers")
## Goes on a seat, and whoever sits there fires everything that has a trigger.
@export var is_control_panel := false
## What firing this does, in a word, such as "Boost". Empty when there is nothing to fire.
@export var trigger := ""

@export_group("Boosters")
## How hard it pushes, in newtons. It pushes towards its own front.
@export var push := 0.0
## How many seconds it pushes.
@export var burn := 0.0
@export var exhaust := Color.WHITE

@export_group("Scoops")
## How hard it throws up a cart in front of it, in newtons.
@export var lift := 0.0
## How many seconds that takes.
@export var lift_time := 0.0

@export_group("Wooden arms")
## How long an arm is that swings down by itself in a crash, in metres.
@export var arm_length := 0.0
## How much it can break on the way, compared to the `strength` of parts.
@export var arm_power := 0.0

@export_group("Riders")
@export var body_scale := 1.0

@export_group("Junk")
## How many of these fit on one cart. 0 is as many as you like.
@export var most_on_cart := 0
## Gone for good at the slightest knock, with nothing left to carry home.
@export var is_fragile := false
## Cash your team gets when this is still in one piece after a crash. Only the best one counts.
@export var survival_bonus := 0
## A chicken sits inside, and gets out in a crash.
@export var has_chicken := false


func is_steering() -> bool:
	return steering > 0.0


## The cart's floor, which everything else hangs from.
func is_base() -> bool:
	return holds > 0.0


## Turns with everything on it when a friend sits there.
func is_swivel() -> bool:
	return swivel_holds > 0.0


## A cart has at most one of these, and it has its own place.
func is_one_per_cart() -> bool:
	return is_steering() or is_base() or is_control_panel


## Nobody can use a second one.
func is_single() -> bool:
	return is_one_per_cart() or most_on_cart == 1


func name_shown() -> String:
	return title if title else resource_path.get_file().get_basename().replace("_", " ")


## How well it keeps someone on the cart, or "" when it isn't a seat.
func seat_words() -> String:
	if not is_seat:
		return ""
	var words := "Barely keeps anyone in"
	if keeps_in > 1.0:
		words = "Keeps people in %s times as well as a metal pail" % String.num(keeps_in, 2)
	return words + (", even upside down" if has_belt else "")


## How good it is for steering, or "" when it has nothing to do with that.
func steering_words() -> String:
	if role != Role.WHEEL and not is_steering():
		return ""
	var control := turning if role == Role.WHEEL else steering
	return "Steering: %d%%. Steadiness: %d%%" % [roundi(control * 100.0), roundi(steadiness * 100.0)]
