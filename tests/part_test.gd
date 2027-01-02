class_name PartTest
extends PretendPlayer
## Checks every part there is, so a new one is tested as soon as its file exists: its model fits its
## box, every seat fits under both people, and carts with each wheel, base and booster roll.
## godot --headless --fixed-fps 60 -- --parts

## How far a model may stick out of its box, in metres. What sticks out goes through everything.
const STICKS_OUT := 0.35
## The backs of seats don't stop anything, and neither does an antenna.
const FREE_ABOVE := 1.0
const SECONDS := 5

var _carts := {}
var _top := {}
var _lowest := {}


static func from_command_line(game: Node) -> PartTest:
	return PartTest.new(game) if "--parts" in OS.get_cmdline_user_args() else null


func _ready() -> void:
	seed(1)
	await _wait(5)
	RenderingServer.render_loop_enabled = false
	for type in PartLibrary.for_building():
		_check_model(type)
		_prepare(type)
	_put_on_hill("nothing", StarterCarts.plan("Box"))
	await _roll()
	for type: String in _carts:
		if type != "nothing":
			_judge(type)
	if _shots:
		await _shoot_shop()
	_finish("PARTS")


func _check_model(type: String) -> void:
	var def := PartLibrary.find(type)
	var look: Node3D = def.look.build(def.size, def.color, def.finish)
	add_child(look)
	var around := AABB(-def.size / 2.0, def.size)
	for mesh: MeshInstance3D in look.find_children("*", "MeshInstance3D", true, false):
		around = around.merge(mesh.global_transform * mesh.get_aabb())
	var below := (around.position + def.size / 2.0).abs()
	var above := (around.end - def.size / 2.0).abs()
	var out := maxf(below[below.max_axis_index()], maxf(above.x, above.z))
	# A barrel or a crane arm may reach past it. What it meets is up to CartSweep.
	var reach := maxf(def.muzzle.length() - def.size.z / 2.0, 0.0)
	# The same goes for a wooden arm that leans back.
	reach = maxf(reach, def.arm_length * 0.3)
	var is_low := above.y < FREE_ABOVE + def.arm_length
	_expect(out < STICKS_OUT + reach and is_low, "%s fits its box: %.2f m out" % [type, out])
	look.free()


## Makes a cart to try it on, if it is a kind that changes how a cart rolls.
func _prepare(type: String) -> void:
	var def := PartLibrary.find(type)
	var plan := StarterCarts.plan("Box")
	if def.is_base():
		CartBase.change(plan, type)
	elif def.role == PartDef.Role.WHEEL:
		for part in plan:
			part.type = type if part.def().role == PartDef.Role.WHEEL else part.type
	elif def.push > 0.0:
		CartBase.change(plan, "banana_base")
		plan = BoosterTest.add_booster(plan, type)
	elif def.is_seat and not def.is_swivel():
		for i in plan.size():
			if plan[i].def().is_seat and plan[i].type != type:
				_expect(SeatSwap.problem(plan, i, type) == "", type + " fits where a pail was")
				SeatSwap.change(plan, i, type)
		_expect(PlanTree.is_sound(plan), "and the cart can be built")
	else:
		return
	_put_on_hill(type, plan)


func _put_on_hill(type: String, plan: Array[PlannedPart]) -> void:
	var cart := Cart.new(plan, "blue", Color.WHITE, _game.run.context)
	# Out of each other's way, but all on the same road.
	cart.collision_layer = 0
	cart.collision_mask = Layers.GROUND
	var z := _ground().start_z()
	cart.position = Vector3(0, _ground().height(0, z) + CrashRun.DROP - CartCheck.of(plan).lowest, z)
	cart.basis = Basis(Vector3.RIGHT, _ground().slope(0, z))
	add_child(cart)
	cart.launch(CrashRun.START_SPEED)
	_carts[type] = cart


func _roll() -> void:
	for i in SECONDS * 60:
		await _wait(1)
		for type: String in _carts:
			var cart: Cart = _carts[type]
			if i == 20 and cart.triggers.all():
				cart.triggers.pull(1)
			_top[type] = maxf(_top.get(type, 0.0), cart.linear_velocity.length())
			_lowest[type] = minf(_lowest.get(type, 1.0), cart.global_basis.y.y)


## A picture of every page of the shop, with everything unlocked.
func _shoot_shop() -> void:
	for cart: Cart in _carts.values():
		cart.queue_free()
	RichShop.fill(_game.duel.shop)
	_game.open_build()
	var workshop: Workshop = _game.build.workshop
	workshop._builder.position = Workshop.STAND * 0.75
	get_viewport().disable_3d = true
	RenderingServer.render_loop_enabled = true
	await _wait(PartLibrary.for_building().size() * 2 + 20)
	await _key(KEY_E)
	for i in ShopPanel.FAMILIES.size():
		workshop._panel._tabs.open(workshop._panel._branches[i])
		await _wait(2)
		await _shoot("shop_%s" % ShopPanel.FAMILIES.values()[i])


func _judge(type: String) -> void:
	var words := "%s: top %.1f m/s, tipped to %.2f" % [type, _top[type], _lowest[type]]
	var least: float = _top.nothing + 0.5 if PartLibrary.find(type).push > 0.0 else 10.0
	_expect(_top[type] > least and _lowest[type] > 0.6, words)
