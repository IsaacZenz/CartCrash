class_name TheatreGoer
extends PretendPlayer
## What the tests of the replay theatre share.


## An empty shelf of their own, because tests run side by side.
func _use_shelf(folder: String) -> void:
	TapeShelf.folder = folder
	TapeShelf.is_on = true
	_empty_shelf()


## Removes only what the test saved.
func _empty_shelf() -> void:
	if DirAccess.dir_exists_absolute(TapeShelf.folder):
		for name in DirAccess.get_files_at(TapeShelf.folder):
			DirAccess.remove_absolute(TapeShelf.folder.path_join(name))


## The newest one.
func _tape() -> Tape:
	return TapeShelf.read(TapeShelf.paths()[0])


func _theatre() -> Theatre:
	return _game._replays.theatre


func _projector() -> Projector:
	return _theatre()._projector


func _player() -> TapePlayer:
	return _projector().player


func _copy() -> ReplayRun:
	return _player().run
