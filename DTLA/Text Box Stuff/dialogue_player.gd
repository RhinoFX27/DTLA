extends CanvasLayer

@onready var textbox_ui = $TextboxUI
@onready var left_portrait = $Portraits/LeftPortrait
@onready var right_portrait = $Portraits/RightPortrait

# Preload your character textures here
var textures = {
	"Cabrini": preload("res://Text Box Stuff/cabrini_testing_image.png"),
	"NPC": preload("res://Text Box Stuff/npc1_testing_image.png")
}

# The dialogue timeline. 
# 'side' determines which portrait slot ("left", "right", or "none" for inner thoughts)
var dialogue_timeline: Array[Dictionary] = [
	{"name": "Cabrini", "side": "left", "line": "This place is insane."},
	{"name": "Cabrini", "side": "left", "line": "Literally... There are tentacles everywhere"},
	{"name": "NPC", "side": "right", "line": "I think we should get out of here!"},
	{"name": "Cabrini", "side": "left", "line": "We need to help our neighbors first."},
	{"name": "NPC", "side": "right", "line": "You're right..."},
	{"name": "NPC", "side": "right", "line": "Good luck with that!"}
]

var current_line_index: int = 0
var portrait_tween: Tween

func _ready() -> void:
	textbox_ui.all_text_completed.connect(end_dialogue)
	textbox_ui.text_line_completed.connect(_on_textbox_finished_line)
	hide_dialogue_system()

# Call this function from your main game (e.g., when touching an NPC or trigger box)
func start_dialogue() -> void:
	current_line_index = 0
	print("PRESSED")
	
	# 1. Freeze the game world under this scene
	get_tree().paused = true
	
	# 2. Reset and display portraits
	left_portrait.modulate = Color(1, 1, 1, 0) # Start hidden/invisible
	right_portrait.modulate = Color(1, 1, 1, 0)
	left_portrait.show()
	right_portrait.show()
	textbox_ui.show()
	
	advance_dialogue()

func advance_dialogue() -> void:
	if current_line_index < dialogue_timeline.size():
		var current_data = dialogue_timeline[current_line_index]
		current_line_index += 1
		
		# Update UI text
		textbox_ui.Que_text(current_data["name"], current_data["line"])
		
		# Animate the portraits based on who is speaking
		update_portraits(current_data["name"], current_data["side"])
	else:
		end_dialogue()

func update_portraits(speaker_name: String, active_side: String) -> void:
	# Clean up any lingering animations from the previous line
	if portrait_tween and portrait_tween.is_valid():
		portrait_tween.kill()
		
	# Create a parallel tween to animate focus changes simultaneously
	portrait_tween = create_tween().set_parallel(true)
	
	# Setup Left Portrait configuration
	if active_side == "left":
		left_portrait.texture = textures[speaker_name]
		# Active speaker: Full opacity (1.0), slightly scaled up
		portrait_tween.tween_property(left_portrait, "modulate", Color(1, 1, 1, 1), 0.2)
		portrait_tween.tween_property(left_portrait, "scale", Vector2(1.1, 1.1), 0.2)
		# Trigger the clean layout bounce
		animate_talking_bounce(left_portrait)
	else:
		# Inactive or empty: Half opacity (0.5), return to standard scale
		var target_alpha = 0.5 if left_portrait.texture != null else 0.0
		portrait_tween.tween_property(left_portrait, "modulate", Color(1, 1, 1, target_alpha), 0.2)
		portrait_tween.tween_property(left_portrait, "scale", Vector2(1.0, 1.0), 0.2)

	# Setup Right Portrait configuration
	if active_side == "right":
		right_portrait.texture = textures[speaker_name]
		# Active speaker: Full opacity (1.0), slightly scaled up
		portrait_tween.tween_property(right_portrait, "modulate", Color(1, 1, 1, 1), 0.2)
		portrait_tween.tween_property(right_portrait, "scale", Vector2(1.1, 1.1), 0.2)
		# Trigger the clean layout bounce
		animate_talking_bounce(right_portrait)
	else:
		# Inactive or empty: Half opacity (0.5), return to standard scale
		var target_alpha = 0.5 if right_portrait.texture != null else 0.0
		portrait_tween.tween_property(right_portrait, "modulate", Color(1, 1, 1, target_alpha), 0.2)
		portrait_tween.tween_property(right_portrait, "scale", Vector2(1.0, 1.0), 0.2)


# Simple rapid talking movement tween (Optimized for Corner-Anchored Control Nodes)
func animate_talking_bounce(target_sprite: TextureRect) -> void:
	# 1. Enforce correct pivot layout bounds (Bottom Center of the graphic)
	# This ensures the 1.1x scale expansion balloons upward instead of eating into the floor
	target_sprite.pivot_offset = Vector2(target_sprite.size.x / 2, target_sprite.size.y)
	
	# 2. Capture its exact static layout position baseline right now
	var base_y = target_sprite.position.y
	
	var bounce_tween = create_tween()
	
	# 3. Hop absolute: Float smoothly upward by 15 pixels
	bounce_tween.tween_property(target_sprite, "position:y", base_y - 15, 0.08)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		
	# 4. Fall absolute: Snap firmly back down onto the captured base baseline
	bounce_tween.tween_property(target_sprite, "position:y", base_y, 0.12)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

func _on_textbox_finished_line() -> void:
	advance_dialogue()

func end_dialogue() -> void:
	hide_dialogue_system()
	# Unpause the main game scene tree so gameplay seamlessly resumes
	get_tree().paused = false

func hide_dialogue_system() -> void:
	left_portrait.hide()
	right_portrait.hide()
	left_portrait.texture = null
	right_portrait.texture = null
	textbox_ui.Hide_textbox()
