class_name Pop
## Makes something on the screen jump for a moment, so you notice that it changed.

const TIME := 0.35


static func jump(what: Control, size := 1.35) -> void:
	if not what.is_inside_tree():
		return
	what.pivot_offset_ratio = Vector2(0.5, 0.5)
	what.scale = Vector2.ONE * size
	var tween := what.create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(what, "scale", Vector2.ONE, TIME)
