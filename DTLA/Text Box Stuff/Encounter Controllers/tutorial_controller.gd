extends EncounterController

# Tasks when they are first mentioned
var has_game_introduced: bool = false
var has_played_row: bool = false
var has_played_col: bool = false
var has_enemy_hurt: bool = false
var has_player_hurt: bool = false
var has_player_used_action_card: bool = false
var has_player_hit_black_jack: bool = false
var has_player_hit_bust: bool = false
var has_player_pushed_edge: bool = false
var has_player_selected_charm: bool = false

# Tasks once their criteria have been completed by the player
var has_played_row_completed: bool = false
var has_played_col_completed: bool = false
var has_enemy_hurt_completed: bool = false
var has_player_hurt_completed: bool = false
var has_player_used_action_card_completed: bool = false
var has_player_hit_black_jack_completed: bool = false
var has_player_hit_bust_completed: bool = false
var has_player_pushed_edge_completed: bool = false
var has_player_selected_charm_completed: bool = false

var has_player_won: bool = false

var player_tasks_complete = []
var player_tasks_in_progress = []

const TIME_BETWEEN_HINTS = 1.5
var hint_cooldown = TIME_BETWEEN_HINTS

func _process(delta: float) -> void:
	if not can_play_dialogue(): return
	if hint_cooldown > 0.0:
		hint_cooldown -= delta
		return
	
	hint_cooldown = TIME_BETWEEN_HINTS
	_process_ready_tasks()
	_process_completed_tasks()
	
	
	if should_trigger("has_player_won", config.player_won_tutorial_dialouge, fight_scene.enemy.current_hp <= 0):
		trigger_dialogue(config.player_won_tutorial_dialouge, "has_player_won")
		get_parent().is_game_over_sequence_active = true



func _process_ready_tasks():
	if not can_play_dialogue(): return
	var next_ready_task = _get_next_ready_task()
	if next_ready_task == null: return
	
	if should_trigger("has_game_introduced", config.game_introduced_dialogue, next_ready_task == GlobalRunManager.TUTORIAL_TASKS.GAME_INTRODUCED):
		trigger_dialogue(config.game_introduced_dialogue, "has_game_introduced")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.GAME_INTRODUCED, GlobalRunManager.TUTORIAL_TASK_STATE.COMPLETED)
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.PLAY_ROW, GlobalRunManager.TUTORIAL_TASK_STATE.READY)
		
	elif should_trigger("has_played_row", config.played_row_dialogue, next_ready_task == GlobalRunManager.TUTORIAL_TASKS.PLAY_ROW):
		trigger_dialogue(config.played_row_dialogue, "has_played_row")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.PLAY_ROW, GlobalRunManager.TUTORIAL_TASK_STATE.INTRODUCED)
		
	elif should_trigger("has_played_col", config.played_col_dialogue, next_ready_task == GlobalRunManager.TUTORIAL_TASKS.PLAY_COL):
		trigger_dialogue(config.played_col_dialogue, "has_played_col")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.PLAY_COL, GlobalRunManager.TUTORIAL_TASK_STATE.INTRODUCED)
	
	elif should_trigger("has_player_hit_black_jack", config.player_hit_blackjack_dialogue, next_ready_task == GlobalRunManager.TUTORIAL_TASKS.HIT_BLACK_JACK):
		trigger_dialogue(config.player_hit_blackjack_dialogue, "has_player_hit_black_jack")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.HIT_BLACK_JACK, GlobalRunManager.TUTORIAL_TASK_STATE.INTRODUCED)
		
	elif should_trigger("has_player_hurt", config.player_hurt_dialogue, next_ready_task == GlobalRunManager.TUTORIAL_TASKS.PLAYER_HURT):
		trigger_dialogue(config.player_hurt_dialogue, "has_player_hurt")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.PLAYER_HURT, GlobalRunManager.TUTORIAL_TASK_STATE.INTRODUCED)
	
	elif should_trigger("has_enemy_hurt", config.enemy_hurt_tutorial_dialogue, next_ready_task == GlobalRunManager.TUTORIAL_TASKS.HURT_ENEMY):
		trigger_dialogue(config.enemy_hurt_tutorial_dialogue, "has_enemy_hurt")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.HURT_ENEMY, GlobalRunManager.TUTORIAL_TASK_STATE.INTRODUCED)
	
	elif should_trigger("has_player_hit_bust", config.player_hit_bust_dialogue, next_ready_task == GlobalRunManager.TUTORIAL_TASKS.HIT_BUST):
		trigger_dialogue(config.player_hit_bust_dialogue, "has_player_hit_bust")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.HIT_BUST, GlobalRunManager.TUTORIAL_TASK_STATE.INTRODUCED)
	
	elif should_trigger("has_player_pushed_edge", config.player_pushed_edge_dialogue, next_ready_task == GlobalRunManager.TUTORIAL_TASKS.PUSH_EDGE):
		trigger_dialogue(config.player_pushed_edge_dialogue, "has_player_pushed_edge")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.PUSH_EDGE, GlobalRunManager.TUTORIAL_TASK_STATE.INTRODUCED)
	
	elif should_trigger("has_player_used_action_card", config.player_used_action_card_dialogue, next_ready_task == GlobalRunManager.TUTORIAL_TASKS.PLAYER_USE_ACTION):
		trigger_dialogue(config.player_used_action_card_dialogue, "has_player_used_action_card")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.PLAYER_USE_ACTION, GlobalRunManager.TUTORIAL_TASK_STATE.INTRODUCED)
		
	elif should_trigger("has_player_selected_charm", config.player_selected_charm_dialogue, next_ready_task == GlobalRunManager.TUTORIAL_TASKS.SELECT_CHARM):
		trigger_dialogue(config.player_selected_charm_dialogue, "has_player_selected_charm")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.SELECT_CHARM, GlobalRunManager.TUTORIAL_TASK_STATE.INTRODUCED)

func _get_next_ready_task():
	for task in GlobalRunManager.tutorial_task_journal:
		if GlobalRunManager.tutorial_task_journal[task] == GlobalRunManager.TUTORIAL_TASK_STATE.READY:
			if task not in player_tasks_in_progress:
				player_tasks_in_progress.append(task)
				return task
	return null


func _process_completed_tasks():
	if not can_play_dialogue(): return
	var next_completed_task = _get_next_completed_task()
	if next_completed_task == null: return
	
	if should_trigger("has_played_row_completed", config.played_row_end_dialogue, next_completed_task == GlobalRunManager.TUTORIAL_TASKS.PLAY_ROW):
		trigger_dialogue(config.played_row_end_dialogue, "has_played_row_completed")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.PLAY_COL, GlobalRunManager.TUTORIAL_TASK_STATE.READY)
		
	elif should_trigger("has_played_col_completed", config.played_col_end_dialogue, next_completed_task == GlobalRunManager.TUTORIAL_TASKS.PLAY_COL):
		trigger_dialogue(config.played_col_end_dialogue, "has_played_col_completed")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.HIT_BLACK_JACK, GlobalRunManager.TUTORIAL_TASK_STATE.READY)
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.HIT_BUST, GlobalRunManager.TUTORIAL_TASK_STATE.READY)
		
	elif should_trigger("has_player_hit_black_jack_completed", config.player_hit_blackjack_end_dialogue, next_completed_task == GlobalRunManager.TUTORIAL_TASKS.HIT_BLACK_JACK):
		trigger_dialogue(config.player_hit_blackjack_end_dialogue, "has_player_hit_black_jack_completed")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.HURT_ENEMY, GlobalRunManager.TUTORIAL_TASK_STATE.READY)
		
	elif should_trigger("has_player_hit_bust_completed", config.player_hit_bust_end_dialogue, next_completed_task == GlobalRunManager.TUTORIAL_TASKS.HIT_BUST):
		trigger_dialogue(config.player_hit_bust_end_dialogue, "has_player_hit_bust_completed")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.PLAYER_HURT, GlobalRunManager.TUTORIAL_TASK_STATE.READY)
	
	elif should_trigger("has_player_hurt_completed", config.player_hurt_end_dialogue, next_completed_task == GlobalRunManager.TUTORIAL_TASKS.PLAYER_HURT):
		trigger_dialogue(config.player_hurt_end_dialogue, "has_player_hurt_completed")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.PUSH_EDGE, GlobalRunManager.TUTORIAL_TASK_STATE.READY)
	
	elif should_trigger("has_enemy_hurt_completed", config.enemy_hurt_tutorial_end_dialogue, next_completed_task == GlobalRunManager.TUTORIAL_TASKS.HURT_ENEMY):
		trigger_dialogue(config.enemy_hurt_tutorial_end_dialogue, "has_enemy_hurt_completed")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.PLAYER_USE_ACTION, GlobalRunManager.TUTORIAL_TASK_STATE.READY)
	
	elif should_trigger("has_player_pushed_edge_completed", config.player_pushed_edge_end_dialogue, next_completed_task == GlobalRunManager.TUTORIAL_TASKS.PUSH_EDGE):
		trigger_dialogue(config.player_pushed_edge_end_dialogue, "has_player_pushed_edge_completed")
	
	elif should_trigger("has_player_used_action_card_completed", config.player_used_action_card_end_dialogue, next_completed_task == GlobalRunManager.TUTORIAL_TASKS.PLAYER_USE_ACTION):
		trigger_dialogue(config.player_used_action_card_end_dialogue, "has_player_used_action_card_completed")
		GlobalRunManager.set_tutorial_task_state(GlobalRunManager.TUTORIAL_TASKS.SELECT_CHARM, GlobalRunManager.TUTORIAL_TASK_STATE.READY)


func _get_next_completed_task():
	for task in GlobalRunManager.tutorial_task_journal:
		if GlobalRunManager.tutorial_task_journal[task] == GlobalRunManager.TUTORIAL_TASK_STATE.COMPLETED:
			if task not in player_tasks_complete:
				player_tasks_complete.append(task)
				return task
	return null
