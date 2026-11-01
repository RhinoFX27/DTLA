extends Node2D


@export var max_scale: Vector2 = Vector2(3.0, 3.0)
@export var min_scale: Vector2 = Vector2(1.0, 1.0)
@export var animation_time: float = 3.0



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tween = get_tree().create_tween()
	tween.bind_node(self)
	tween.set_ease(Tween.EASE_IN_OUT);
	tween.tween_property($VignetteSprite, "scale", max_scale, animation_time);
	tween.tween_property($VignetteSprite, "scale", min_scale, animation_time / 2);
	tween.set_loops()
	#tween.tween_property($VignetteSprite, "self_modulate", Color(1.0, 1.0, 1.0, min_opacity), animation_time);
	#tween.tween_property($VignetteSprite, "self_modulate", Color(1.0, 1.0, 1.0, max_opacity), animation_time);
