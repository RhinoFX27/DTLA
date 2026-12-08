extends Node2D

@export var max_look_distance: float = 25.0 
@export var smooth_speed: float = 15.0  

@onready var eye_back: Sprite2D = $EyeBack

var origin_pos: Vector2

func _ready() -> void:
	origin_pos = eye_back.position

func _process(delta: float) -> void:
	var mouse_pos = to_local(get_global_mouse_position())
	var offset = mouse_pos - origin_pos
	offset = offset.limit_length(max_look_distance)
	var target = origin_pos + offset
	
	eye_back.position = eye_back.position.lerp(target, smooth_speed * delta)
