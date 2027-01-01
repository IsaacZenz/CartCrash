class_name Teacher
extends Node
## Shows a new player one thing at a time, where and when they need it. It never holds the game up,
## and it works the same for someone who joins a friend halfway.
##
## Lessons belong to a part of the game, not to a round. Whoever joins in round ten still gets them.

## Seconds to enjoy having done it.
const CHEER := 0.7

var _build: BuildTime
var _run: CrashRun
var _slip := LessonSlip.new()
var _set: LessonSet
## The workshop's id, or the phase that the set is for.
var _moment := -1
var _edition := 0
var _now: Lesson
var _shown_for := 0.0
var _cheer := 0.0
## Lessons that had their time, in this part of the game.
var _set_aside: Array[Lesson] = []


func _init(build: BuildTime) -> void:
	_build = build
	add_child(_slip)


func follow(run: CrashRun) -> void:
	_run = run
	_set = null
	_moment = -1


func _process(delta: float) -> void:
	if _set and _set.is_alive():
		_check(delta)
	var moment: int = _build.workshop.get_instance_id() if _build.is_open() else _run.phase
	if moment != _moment or _edition != LessonBook.edition:
		_start(moment)
	_cheer -= delta
	if _cheer > 0.0:
		return
	_now = _next()
	if not _now or not _set.can_teach():
		_slip.clear()
		return
	if not PopUps.is_open():
		_shown_for += delta
	_slip.teach(_now.words.call(), _now.spot.call(), _set.down)
	if _shown_for > _now.patience:
		_set_aside.append(_now)
		LessonBook.tell(_now.id)
		_shown_for = 0.0


## Doing something before you are told counts too.
func _check(delta: float) -> void:
	_set.watch(delta)
	for lesson in _set.lessons:
		if LessonBook.is_learned(lesson.id) or not lesson.is_done.call():
			continue
		LessonBook.learn(lesson.id)
		if lesson == _now:
			_now = null
			_shown_for = 0.0
			_cheer = CHEER
			_slip.cheer()


func _start(moment: int) -> void:
	if _now and _shown_for > CHEER and _edition == LessonBook.edition:
		LessonBook.tell(_now.id)
	_moment = moment
	_edition = LessonBook.edition
	_now = null
	_cheer = 0.0
	_shown_for = 0.0
	_set_aside.clear()
	_set = _make_set()


## Null for the parts of the game without lessons. In a crash you only watch.
func _make_set() -> LessonSet:
	if _build.is_open():
		return _build.workshop.make_lessons()
	match _run.phase:
		CrashRun.Phase.RIDE:
			return RideLessons.new(_run)
		CrashRun.Phase.SCAVENGE:
			return ScrapLessons.new(_run)
	return null


func _next() -> Lesson:
	if _set:
		for lesson in _set.lessons:
			if not LessonBook.is_learned(lesson.id) and lesson not in _set_aside:
				return lesson
	return null
