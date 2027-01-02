class_name Stage
extends Node3D
## The hilltop during the ceremony: the podium, your battered cart, a cup, and everyone you beat on the
## way here. It looks towards -Z, down the hill.

const WOOD := Color("a8713f")
const CARPET := Color("a51f2d")
const GOLD := Color("dba728")
const CART_AT := Vector3(4.6, 0, 1.6)
const CUP_AT := Vector3(-4.4, 0, 1.4)
## The first loser, and the others next to them.
const LOSERS_AT := Vector3(2.1, 0, -3.6)
const STAND_TALL := 0.5
## The crowd stands on both sides of the carpet, this far out, in rows going away from the podium.
const CROWD_X := 3.5
const CROWD_Z := -2.6
const ROW := 1.25
## Everyone in the crowd, from rivals/kinds. Left and right take turns.
const CROWD: Array[String] = ["townsfolk/0", "granny/0", "farmer/0", "businessman/0", "pirate/0", "police/0",
	"trooper/0", "prisoner/0", "builder/0", "granny/1", "pirate/1", "farmer/1"]

## The team on the podium.
var team := Teams.BLUE
var winners: Array[Winner]
var party := Party.new()


func _init(run: CrashRun) -> void:
	var setup := run.setup
	position = Hill.on_ground(0, Workshop.place_z())
	team = setup.versus.get("champion", Teams.BLUE)
	winners = Winner.of(setup.casts[team])
	for i in winners.size():
		_add_block(winners[i])
		var person := Cheerer.winner(winners[i].seat, team, setup.casts[team], i)
		person.position = winners[i].spot
		add_child(person)
	add_child(Meshes.box(Vector3(1.7, 0.05, 9.0), CARPET, Vector3(0, 0.06, -5.2), "fabric", 0.01))
	add_child(Meshes.box(Vector3(winners.size() * Winner.WIDE + 1.0, 0.24, Winner.DEEP + 1.2), WOOD, Vector3(0, 0.02, 0),
		"wood"))
	_add_cart(setup.blue_plan if team == Teams.BLUE else setup.red_plan, run.context)
	_add_cup()
	_add_crowd()
	if setup.versus:
		_add_losers(setup.casts[Teams.other(team)])
	add_child(Banner.new(maxf(winners.size() * Winner.WIDE + 1.6, 5.4)))
	add_child(party)


## Every block says 1.
func _add_block(winner: Winner) -> void:
	var tall := winner.spot.y
	var block := Node3D.new()
	block.position = winner.spot * Vector3(1, 0, 1)
	block.add_child(Meshes.box(Vector3(Winner.WIDE - 0.04, tall, Winner.DEEP), Color("f1ece0"), Vector3(0, tall / 2.0, 0)))
	block.add_child(Meshes.box(Vector3(Winner.WIDE, 0.07, Winner.DEEP + 0.06), GOLD, Vector3(0, tall - 0.05, 0), "gold"))
	var number := Label3D.new()
	number.text = "1"
	number.font = SignLook.title_font()
	number.font_size = 160
	number.pixel_size = 0.0033
	number.modulate = CARPET
	number.outline_size = 0
	number.position = Vector3(0, 0.12 + (tall - 0.19) / 2.0, -Winner.DEEP / 2.0 - 0.006)
	number.rotation.y = PI
	block.add_child(number)
	add_child(block)


## Without the people, because they are on the podium.
func _add_cart(plan: Array[PlannedPart], context: RunContext) -> void:
	var stand := Node3D.new()
	stand.position = _on_grass(CART_AT)
	stand.add_child(Meshes.cylinder(2.1, STAND_TALL, WOOD, Vector3(0, STAND_TALL / 2.0 - 0.1, 0), 2.0, "wood"))
	stand.add_child(Meshes.ring(2.08, 0.09, GOLD, Vector3(0, STAND_TALL - 0.1, 0), "gold"))
	var cart := DisplayCart.make(plan, STAND_TALL - 0.1 - CartCheck.of(plan).lowest, context)
	cart.set_physics_process(false)
	for part in cart.parts:
		part.visual.visible = not part.is_rider()
	cart.rotation.y = 0.75
	stand.add_child(cart)
	add_child(stand)


func _add_cup() -> void:
	var cup := Cup.new()
	cup.position = _on_grass(CUP_AT)
	add_child(cup)


func _add_crowd() -> void:
	for i in CROWD.size():
		var side := 1.0 if i % 2 else -1.0
		var row := i / 4
		var aside := CROWD_X + (1.15 if i % 4 > 1 else 0.0) + 0.2 * (row % 2)
		var rival := Cheerer.rival(CROWD[i], i)
		rival.position = _on_grass(Vector3(side * aside, 0, CROWD_Z - row * ROW))
		# They look at the podium.
		rival.face(atan2(rival.position.x, rival.position.z))
		add_child(rival)


## The other team stands on the ground next to the podium, and has to watch.
func _add_losers(cast: Array[String]) -> void:
	var beaten := Winner.of(cast)
	for i in beaten.size():
		var loser := Cheerer.loser(beaten[i].seat, Teams.other(team), cast)
		loser.position = _on_grass(LOSERS_AT + Vector3(i * 0.95, 0, 0.25 * (i % 2)))
		loser.face(-0.5)
		add_child(loser)


## The ground isn't quite flat.
func _on_grass(spot: Vector3) -> Vector3:
	return spot + Vector3.UP * (Hill.height(spot.x, position.z + spot.z) - position.y)
