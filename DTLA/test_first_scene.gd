extends Node

@onready var fight_scene = $Main_v2
@onready var dialogue_player = $DialoguePlayer

var has_triggered_low_sanity_dialogue: bool = false
var has_triggered_enemy_hurt_dialogue: bool = false

func _process(_delta: float) -> void:
	check_has_triggered_low_sanity_dialogue()
	check_has_triggered_enemy_hurt_dialogue()


func check_has_triggered_low_sanity_dialogue():
	# guard agaisnt repeated dialogues.
	if has_triggered_low_sanity_dialogue:
		return
		
	# check if the fight_scene node has loaded and initialized fully
	if not is_instance_valid(fight_scene):
		return
	
	if fight_scene.sanity < 80:
		# lock to prevent future repeats
		has_triggered_low_sanity_dialogue = true
		start_low_sanity_cutscene()

func check_has_triggered_enemy_hurt_dialogue():
	if has_triggered_enemy_hurt_dialogue:
		return
	
	if not is_instance_valid(fight_scene):
		return
	
	if fight_scene.enemy_health <= 40:
		has_triggered_enemy_hurt_dialogue = true
		dialogue_player.start_dialogue("res://Text Box Stuff/DialogueFiles/test6.json")
		

func start_low_sanity_cutscene() -> void:
	print("sanity dropped below 80! Pausing battle and starting dialogue.")
	dialogue_player.start_dialogue("res://Text Box Stuff/DialogueFiles/test5.json")
