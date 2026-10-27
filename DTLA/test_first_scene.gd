extends Node

@onready var fight_scene = $Main_v2
@onready var dialogue_player = $DialoguePlayer

var has_triggered_low_sanity_dialogue: bool = false
var has_triggered_enemy_hurt_dialogue: bool = false
var has_triggered_enemy_dead_dialogue: bool = false

func _process(_delta: float) -> void:
	check_has_triggered_low_sanity_dialogue()
	check_has_triggered_enemy_hurt_dialogue()
	check_has_triggered_enemy_dead_dialogue()


func return_if_not_available(flag: bool) -> bool:
	# guard agaisnt repeated dialogues.
	if flag:
		return true
		
	# check if the fight_scene node has loaded and initialized fully
	if not is_instance_valid(fight_scene) or not is_instance_valid(dialogue_player):
		return true
	
	return false

func check_has_triggered_low_sanity_dialogue():
	if return_if_not_available(has_triggered_low_sanity_dialogue):
		return
	
	if fight_scene.sanity < 80:
		# lock to prevent future repeats
		has_triggered_low_sanity_dialogue = true
		start_low_sanity_cutscene()

func check_has_triggered_enemy_hurt_dialogue():
	if return_if_not_available(has_triggered_enemy_hurt_dialogue):
		return
	
	if fight_scene.enemy_health <= 40:
		has_triggered_enemy_hurt_dialogue = true
		dialogue_player.start_dialogue("res://Text Box Stuff/DialogueFiles/test6.json")

func check_has_triggered_enemy_dead_dialogue():
	if return_if_not_available(has_triggered_enemy_dead_dialogue):
		return
	
	if fight_scene.enemy_health <= 0:
		has_triggered_enemy_dead_dialogue = true
		dialogue_player.start_dialogue("res://Text Box Stuff/DialogueFiles/test7.json")



func start_low_sanity_cutscene() -> void:
	print("sanity dropped below 80! Pausing battle and starting dialogue.")
	dialogue_player.start_dialogue("res://Text Box Stuff/DialogueFiles/test5.json")
