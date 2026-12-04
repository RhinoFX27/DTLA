extends Sprite2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(self, "rotation", -(2 * PI), 12).as_relative()
