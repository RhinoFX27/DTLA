extends CanvasLayer

@onready var textbox_ui = $TextboxUI
@onready var left_portrait = $Portraits/LeftPortrait
@onready var right_portrait = $Portraits/RightPortrait

# Preload your character textures here
var textures = {
	"Cabrini": {
		"neutral": preload("res://Text Box Stuff/Dialogue Sprites/Cabrini/Cabrini_Neutral.png"),
		"angry": preload("res://Text Box Stuff/Dialogue Sprites/Cabrini/Cabrini_Angry.png"),
		"disgust": preload("res://Text Box Stuff/Dialogue Sprites/Cabrini/Cabrini_Disgust.png"),
		"mad": preload("res://Text Box Stuff/Dialogue Sprites/Cabrini/Cabrini_Mad.png"),
		"dissapointed": preload("res://Text Box Stuff/Dialogue Sprites/Cabrini/Cabrini_Dissapointed.png"),
		"happy": preload("res://Text Box Stuff/Dialogue Sprites/Cabrini/Cabrini_Happy.png"),
	},
	
	"NPC": {
		"neutral": preload("res://Text Box Stuff/Dialogue Sprites/NPCs/npc1_testing_image.png"),
		"angry": preload("res://Text Box Stuff/Dialogue Sprites/NPCs/npc1_angry_testing_image.png"),
		"insane": preload("res://Text Box Stuff/Dialogue Sprites/NPCs/npc1_insane_testing_image.png")
	},
	
	"Monster": {
		"neutral": preload("res://Text Box Stuff/Dialogue Sprites/Monsters/Armadillo/monster_armadillo_neutral.png"),
		"angry": preload("res://Text Box Stuff/Dialogue Sprites/Monsters/Armadillo/monster_armadillo_angry.png")
	},
	
	"Carlos": {
		"neutral": preload("res://Text Box Stuff/Dialogue Sprites/NPCs/Carlos_Neutral.png"),
		"happy": preload("res://Text Box Stuff/Dialogue Sprites/NPCs/Carlos_Happy.png"),
		"talking": preload("res://Text Box Stuff/Dialogue Sprites/NPCs/Carlos_Talking.png"),
	},
	
	"Neme": {
		"neutral": preload("res://Text Box Stuff/Dialogue Sprites/NPCs/Neme_Neutral.png"),
		"happy": preload("res://Text Box Stuff/Dialogue Sprites/NPCs/Neme_Happy.png"),
	},
	
	"Grandma": {
		"neutral": preload("res://Text Box Stuff/Dialogue Sprites/NPCs/Grandma_Neutral.png")
	},
	"Context": {
		"neutral": preload("res://Text Box Stuff/Dialogue Sprites/NPCs/context_empty.png")
	},
}

var dialogue_timeline: Array = []
var current_line_index: int = 0
var portrait_tween: Tween

func _ready() -> void:
	if GlobalRunManager.current_monster != null:
		textures["Monster"]["neutral"] = load(GlobalRunManager.current_monster.neutral_dialogue_sprite)
		textures["Monster"]["angry"] = load(GlobalRunManager.current_monster.angry_dialogue_sprite)
	textbox_ui.all_text_completed.connect(end_dialogue)
	textbox_ui.text_line_completed.connect(_on_textbox_finished_line)
	hide_dialogue_system()


func load_dialogue_from_file(file_path: String) -> void:
	if not FileAccess.file_exists(file_path):
		push_error("Dialogue file not found: " + file_path)
		return
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()
	
	var parsed_data = JSON.parse_string(json_string)
	if parsed_data is Array:
		dialogue_timeline = parsed_data
	else:
		push_error("Failed to parse JSON file array. Check the format")

# Call this function from your main game (e.g., when touching an NPC or trigger box)
func start_dialogue(file_path: String) -> void:
	load_dialogue_from_file(file_path)
	
	current_line_index = 0
	get_tree().paused = true
	
	# 2. Reset and display portraits
	left_portrait.modulate = Color(1, 1, 1, 0) 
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
		
		# get mood value, falls back to "neutral"
		var speaker_mood = current_data.get("mood", "neutral")
		
		# Animate the portraits based on who is speaking
		update_portraits(current_data["name"], current_data["side"], speaker_mood)
	else:
		end_dialogue()

# Helper function to get matching expression if it exists, fallsback to neutral
func get_expression_texture(char_name: String, mood_type: String) -> Texture2D:
	if textures.has(char_name) and textures[char_name].has(mood_type):
		return textures[char_name][mood_type]
	elif textures.has(char_name) and textures[char_name].has("neutral"):
		return textures[char_name]["neutral"] # Fallback expression
	return null

func update_portraits(speaker_name: String, active_side: String, speaker_mood: String) -> void:
	# Clean up any lingering animations from the previous line
	if portrait_tween and portrait_tween.is_valid():
		portrait_tween.kill()
		
	# Create a parallel tween to animate focus changes simultaneously
	portrait_tween = create_tween().set_parallel(true)
	
	
	
	# Setup Left Portrait configuration
	if active_side == "left":
		left_portrait.texture = get_expression_texture(speaker_name, speaker_mood)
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
		right_portrait.texture = get_expression_texture(speaker_name, speaker_mood)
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
	textbox_ui.set_inactive()
	textbox_ui.Hide_textbox()
