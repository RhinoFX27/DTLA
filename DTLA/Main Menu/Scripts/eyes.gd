extends Node2D

@export var max_look_distance: float = 25.0 
@export var smooth_speed: float = 15.0  

@onready var eye_back: Sprite2D = $EyeBack

func _process(delta: float) -> void:
	var target_vector = get_local_mouse_position()
	
	var clamped_target_position = target_vector.limit_length(max_look_distance)
	
	eye_back.position = eye_back.position.lerp(clamped_target_position, smooth_speed * delta)
