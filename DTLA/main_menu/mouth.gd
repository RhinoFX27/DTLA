extends Node2D

@export var activation_radius: float = 250.0  # Distance (in pixels) where the mouth starts opening
@export var bite_radius: float = 50.0
@export var lip_move_distance: float = 30.0   # How many pixels each lip travels at maximum openness
@export var smooth_speed: float = 10.0        # How smoothly the mouth opens/closes
@export var bite_region: Vector2 = Vector2(0, 0);

@onready var top_lip: Sprite2D = $MouthTop
@onready var bottom_lip: Sprite2D = $MouthBottom

# Store the default starting positions set in the editor
var top_lip_start_y: float
var bottom_lip_start_y: float

func _ready() -> void:
	top_lip_start_y = top_lip.position.y
	bottom_lip_start_y = bottom_lip.position.y

func _process(delta: float) -> void:
	# 1. Get the current distance from the center of the mouth to the mouse
	var distance_to_mouse = bite_region.distance_to(get_global_mouse_position())
	
	# 2. Calculate openness ratio (0.0 = completely closed, 1.0 = completely open)
	# remap() smoothly translates the distance into a 0.0 to 1.0 scale
	var open_ratio = remap(distance_to_mouse, activation_radius, 0.0, 0.0, 1.0)
	open_ratio = clamp(open_ratio, 0.0, 1.0) # Prevent the ratio from breaking if mouse goes past center
	
	# 3. Calculate target Y positions based on the openness ratio
	var target_top_y = top_lip_start_y - (lip_move_distance * 0.8 * open_ratio)     # Move up (-)
	var target_bottom_y = bottom_lip_start_y + (lip_move_distance * 1.5 * open_ratio) # Move down (+)
	
	# 4. Smoothly glide the lips to their target positions
	top_lip.position.y = lerp(top_lip.position.y, target_top_y, smooth_speed * delta)
	bottom_lip.position.y = lerp(bottom_lip.position.y, target_bottom_y, smooth_speed * delta)
	
		
		# Only chomp if the mouse is actually close enough to the mouth
	if distance_to_mouse < bite_radius:
		var tween = create_tween().set_parallel(true)
		# Snap the lips tightly shut over 0.05 seconds
		tween.tween_property(top_lip, "position:y", top_lip_start_y, 0.05)
		tween.tween_property(bottom_lip, "position:y", bottom_lip_start_y, 0.05)
