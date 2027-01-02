class_name VacuumTries
extends RefCounted
## The part of GearTest about the vacuum cleaner.

var _test: GearTest
var _tries: GearTries
var _run: CrashRun


func _init(test: GearTest, tries: GearTries) -> void:
	_test = test
	_tries = tries
	_run = test._run


func all() -> void:
	await _tries.equip("vacuum")
	await _fill()
	_test._expect(_run.crowd.loads[0].size() == 4, "and the screen shows them")
	await _test._shoot("vacuum")
	await _try_big()
	await _fill()
	_me().walker.position = _run.context.ground.on_ground(ScrapBin.PLACES.blue.x + 1.8, ScrapBin.PLACES.blue.y)
	await _test._wait(6)
	_test._expect(_me().carrying.loot.is_empty(), "the bin takes all of it")


## Lifting a fridge spills the tank, and putting it down makes the vacuum cleaner work again.
func _try_big() -> void:
	var small := _me().carrying.loot.duplicate()
	var ahead := _me().walker.global_position + _me().walker.facing() * 1.6
	var fridge := BigPiece.drop(_run, _run.context.ground.on_ground(ahead.x, ahead.z))
	await _test._wait(50)
	_test._expect("spill the tank" in _run.crowd.hints[0], "the screen warns you: " + _run.crowd.hints[0])
	await _test._click(MOUSE_BUTTON_RIGHT)
	await _test._wait(8)
	_test._expect(_me().carrying.loot == [fridge], "you can lift something big")
	_test._expect(small.all(func(loot: Loot) -> bool: return loot.is_free()), "and the scrap falls out")
	_test._expect(_is_stowed(), "with the tube on your back")
	await _test._shoot("vacuum_big")
	await _test._wait(60)
	_test._expect(_me().carrying.loot == [fridge], "it sucks nothing up meanwhile")
	await _test._click(MOUSE_BUTTON_RIGHT)
	await _test._wait(4)
	_test._expect(fridge.is_free() and not _is_stowed(), "another click puts it down")
	_test._expect(_me().carrying.tank == 4, "and the vacuum cleaner works again")
	fridge.is_gone = true


func _fill() -> void:
	_me().carrying.drop_all()
	_tries.lay_out("wood", 2.5)
	_tries.lay_out("metal", 3.0)
	await _test._wait(110)
	_test._expect(_me().carrying.loot.size() == 4, "the vacuum cleaner holds four: %d" % _me().carrying.loot.size())


func _is_stowed() -> bool:
	var model := _me().walker.body.model
	return model.find_child("StowedWand", true, false).visible and not model.find_child("HeldWand", true, false).visible


func _me() -> Scavenger:
	return _tries.me()
