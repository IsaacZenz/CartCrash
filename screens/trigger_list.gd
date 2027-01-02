class_name TriggerList
extends CanvasLayer
## On the right during a ride: what you can fire, and the key for each. Everyone only sees
## what is theirs to fire.

const WIDTH := 230
const MARGIN := 16

var _rows := VBoxContainer.new()
var _run: CrashRun


func _ready() -> void:
	var root := Words.layer()
	add_child(root)
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rows.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, MARGIN)
	_rows.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_rows.grow_vertical = Control.GROW_DIRECTION_BOTH
	root.add_child(_rows)


func follow(run: CrashRun) -> void:
	_run = run
	for row in _rows.get_children():
		row.queue_free()
	var parts := run.mine().triggers.all()
	for i in parts.size():
		var is_gunner := run.mine().swivel.gunner_of(parts[i]) == run.my_seat and parts[i].def.shot != ""
		var row := TriggerRow.new("Space" if is_gunner else str(i + 1), parts[i].def)
		row.custom_minimum_size.x = WIDTH
		_rows.add_child(row)


func _process(_delta: float) -> void:
	# In the crash itself nothing may be in the way of the view. The keys still work.
	var is_on := _run.phase in [CrashRun.Phase.READY, CrashRun.Phase.RIDE]
	# The cart is hidden while you build.
	visible = is_on and _run.mine().visible
	if not visible:
		return
	var parts := _run.mine().triggers.all()
	var rows := _rows.get_children().filter(func(row: Node) -> bool: return not row.is_queued_for_deletion())
	for i in parts.size():
		rows[i].visible = _run.mine().triggers.who_fires(parts[i]) == _run.my_seat
		rows[i].show_state(_run.mine().triggers.state(parts[i]), _run.mine().triggers.share_left(parts[i]))
