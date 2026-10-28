extends Line2D
class_name MapDoor

@export var open_deg: int
@export var closed_deg: int

func swing_open() -> void:
	var target = deg_to_rad(open_deg)
	var tween = create_tween()
	
	tween.tween_property(self, "rotation_degrees", open_deg, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	await tween.finished
	return

func swing_closed() -> void:
	var target = deg_to_rad(closed_deg)
	var tween = create_tween()
	
	tween.tween_property(self, "rotation_degrees", closed_deg, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	await tween.finished
	return
