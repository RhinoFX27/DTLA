extends Node

signal encounter_finished

@export_file("*.tscn") var menu_scene_path: String = "res://main_menu/Main_Menu.tscn"

@onready var fight_scene = $Main_v2
@onready var dialogue_player = $DialoguePlayer
@onready var scene_background: Sprite2D = $SceneBackground

var playing_dialogue: bool = false
var is_game_over_sequence_active: bool = false

# These must be passed in when isntantiating
var controller_script: Script
var dialogue_config: CombatDialogueConfig 

func _ready():
	dialogue_player.textbox_ui.all_text_completed.connect(handle_after_dialogue_actions)
	
	if controller_script:
		var encounter_behavior = Node.new()
		encounter_behavior.set_script(controller_script)
		encounter_behavior.name = "EncounterBehaviorController"
		
		encounter_behavior.fight_scene = fight_scene
		encounter_behavior.dialogue_player = dialogue_player
		encounter_behavior.config = dialogue_config
		
		if controller_script.get_path().get_file() == "event_controller.gd":
			fight_scene.visible = false
			scene_background.texture = load(dialogue_config.scene_background)
		
		add_child(encounter_behavior)
	else:
		push_warning("Test Harness spawned without a controller script!")

func handle_after_dialogue_actions() -> void:
	playing_dialogue = false
	if is_game_over_sequence_active:
		get_tree().paused = false
		encounter_finished.emit()
		queue_free()
