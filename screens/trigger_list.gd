class_name TriggerList
extends CanvasLayer
## On the right during a ride: what you can fire, and the key for each. Only whoever is at the
## controls sees it.

const WIDTH := 230
const MARGIN := 16

var _rows := VBoxContainer.new()
var _run: CrashRun
var _seat := ""


func _ready() -> void:
	var root := Words.layer()
	add_child(root)
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rows.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, MARGIN)
	_rows.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_rows.grow_vertical = Control.GROW_DIRECTION_BOTH
	root.add_child(_rows)


## `seat` is the kind of part you are: "driver" or "passenger".
func follow(run: CrashRun, seat: String) -> void:
	_run = run
	_seat = seat
	for row in _rows.get_children():
		row.queue_free()
	var parts := run.player.triggers.all()
	for i in parts.size():
		var row := TriggerRow.new(i + 1, parts[i].def)
		row.custom_minimum_size.x = WIDTH
		_rows.add_child(row)


func _process(_delta: float) -> void:
	var is_on := _run.phase in [CrashRun.Phase.READY, CrashRun.Phase.RIDE, CrashRun.Phase.CRASH]
	# The cart is hidden while you build.
	visible = is_on and _run.player.visible and _run.player.triggers.operator() == _seat
	if not visible:
		return
	var parts := _run.player.triggers.all()
	var rows := _rows.get_children().filter(func(row: Node) -> bool: return not row.is_queued_for_deletion())
	for i in parts.size():
		var left := _run.player.boosters.left(parts[i]) / maxf(parts[i].def.burn, 0.01)
		rows[i].show_state(_run.player.triggers.state(parts[i]), left)
