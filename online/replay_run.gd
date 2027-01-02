class_name ReplayRun
extends CrashRun
## A run that is really happening on the host's computer. Nothing is decided here.


func _init(from: RunSetup) -> void:
	super(from)
	cargo.decides = false
	coop.decides = false
	purse.decides = false
	guns.decides = false
	course.decides = false
	course.things.map(Puppet.make)
	for cart: Cart in [blue, red]:
		cart.arms.decides = false
		Puppet.make(cart)


func _ready() -> void:
	# The host rolls the wheels and tips people out.
	blue.set_physics_process(false)
	red.set_physics_process(false)


func _prepare_scavenge() -> void:
	pass


func start_ride() -> void:
	_enter(Phase.RIDE)
	started.emit()


## After a versus duel nobody grabs scrap, so there this is when everyone hears who won.
func finish(crashed: bool) -> void:
	if setup.versus:
		decided.emit(crashed)
	super(crashed)


func _physics_process(delta: float) -> void:
	clock += delta
	# The host does the pushing. This only keeps the list on the screen right.
	mine().boosters.burn(delta)
	mine().scoops.swing(delta)
	for cart: Cart in [blue, red]:
		cart.swivel.follow()
		CartHubs.turn(cart)
		cart.arms.swing(delta)
	crowd.time_left = maxf(crowd.time_left - delta, 0.0)
