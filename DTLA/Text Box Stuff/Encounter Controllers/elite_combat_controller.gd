extends EncounterController

var has_enemy_first_time: bool = false
var has_low_sanity: bool = false
var has_enemy_hurt: bool = false
var has_enemy_dead: bool = false
var has_player_dead: bool = false
var has_critical_sanity: bool = false

@onready var starting_sanity : float = GlobalRunManager.player_current_sanity


func _process(delta: float) -> void:
	if not can_play_dialogue(): return
	
	if should_trigger("has_enemy_first_time", config.enemy_first_time_dialogue, true):
		trigger_dialogue(config.enemy_first_time_dialogue, "has_enemy_first_time")
		
	elif should_trigger("has_low_sanity", config.low_sanity_dialogue, fight_scene.sanity / starting_sanity < config.low_sanity_threshold):
		trigger_dialogue(config.low_sanity_dialogue, "has_low_sanity")
		
	elif should_trigger("has_critical_sanity", config.critical_sanity_dialogue, fight_scene.sanity / starting_sanity < config.critical_sanity_threshold):
		trigger_dialogue(config.critical_sanity_dialogue, "has_critical_sanity")
		
	elif should_trigger("has_enemy_hurt", config.enemy_hurt_dialogue, fight_scene.enemy.current_hp / float(fight_scene.enemy.max_hp) <= config.enemy_hurt_threshold):
		trigger_dialogue(config.enemy_hurt_dialogue, "has_enemy_hurt")
		
	elif should_trigger("has_enemy_dead", config.enemy_dead_dialogue, fight_scene.enemy.current_hp <= 0):
		get_parent().is_game_over_sequence_active = true
		trigger_dialogue(config.enemy_dead_dialogue, "has_enemy_dead")
		
	elif should_trigger("has_player_dead", config.player_dead_dialogue, fight_scene.sanity <= 0):
		get_parent().is_game_over_sequence_active = true
		trigger_dialogue(config.player_dead_dialogue, "has_player_dead")
