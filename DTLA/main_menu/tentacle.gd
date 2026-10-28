extends Sprite2D


@export var scale_y_amount = 1.2
@export var scaling_time = 2.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var initial_y_scale = $".".scale.y
	var initial_x_scale = $".".scale.x
	var tween = get_tree().create_tween()
	tween.bind_node(self)
	tween.tween_interval(randf_range(0.01, 0.5))
	tween.set_ease(Tween.EASE_IN_OUT);
	tween.tween_property($".", "scale", Vector2(initial_x_scale, initial_y_scale * scale_y_amount), scaling_time);
	tween.tween_property($".", "scale", Vector2(initial_x_scale, initial_y_scale), scaling_time);
	tween.set_loops()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
