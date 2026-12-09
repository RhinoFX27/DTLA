extends Node

signal sanity_changed()
signal sanity_lost(amount: int)
signal task_change(task, state)

const BASE_MAX_SANITY = 100
const MONSTER_POOL = preload("res://Enemy/Scripts/monster_database.gd")

# Player inventory for the current run
var owned_charms: Array[String] = []

# Player stats that persist across rooms
var player_max_sanity: int = BASE_MAX_SANITY
var player_current_sanity: int = BASE_MAX_SANITY:
	set(value):
		var change = value - player_current_sanity
		if change < 0:
			var raw_damage = abs(change)
			var mitigated_damage = _filter_damage_through_charms(raw_damage)
			value = clamp(player_current_sanity - mitigated_damage, 0, player_max_sanity)
			sanity_lost.emit(mitigated_damage)
		else:
			value = clamp(value, 0, player_max_sanity)
		
		player_current_sanity = value
		_check_charms_activate_from_damage()
		sanity_changed.emit()


# Tutorial Related fields
enum TUTORIAL_TASK_STATE {NOT_YET, READY, INTRODUCED, COMPLETED}
enum TUTORIAL_TASKS {
	 GAME_INTRODUCED, PLAY_ROW, PLAY_COL,
	 HURT_ENEMY, PLAYER_HURT,
	 PLAYER_USE_ACTION,
	 HIT_BLACK_JACK, HIT_BUST, PUSH_EDGE,
	 SELECT_CHARM
}
var tutorial_task_journal = {
	TUTORIAL_TASKS.GAME_INTRODUCED: TUTORIAL_TASK_STATE.READY,
	TUTORIAL_TASKS.PLAY_ROW: TUTORIAL_TASK_STATE.NOT_YET,
	TUTORIAL_TASKS.PLAY_COL: TUTORIAL_TASK_STATE.NOT_YET,
	TUTORIAL_TASKS.HURT_ENEMY: TUTORIAL_TASK_STATE.NOT_YET,
	TUTORIAL_TASKS.PLAYER_HURT: TUTORIAL_TASK_STATE.NOT_YET,
	TUTORIAL_TASKS.PLAYER_USE_ACTION: TUTORIAL_TASK_STATE.NOT_YET,
	TUTORIAL_TASKS.HIT_BLACK_JACK: TUTORIAL_TASK_STATE.NOT_YET,
	TUTORIAL_TASKS.HIT_BUST: TUTORIAL_TASK_STATE.NOT_YET,
	TUTORIAL_TASKS.PUSH_EDGE: TUTORIAL_TASK_STATE.NOT_YET,
	TUTORIAL_TASKS.SELECT_CHARM: TUTORIAL_TASK_STATE.NOT_YET,
}
var tutorial_active := false
var tutorial_setting := false

func set_tutorial_task_state(task: TUTORIAL_TASKS, state: TUTORIAL_TASK_STATE):
	tutorial_task_journal[task] = state
	task_change.emit(task, state)

func set_tutorial_task_state_if_introduced(task: TUTORIAL_TASKS, state: TUTORIAL_TASK_STATE):
	if tutorial_task_journal[task] == TUTORIAL_TASK_STATE.INTRODUCED:
		tutorial_task_journal[task] = state
		task_change.emit(task, state)

func reset_all_tutorial_tasks():
	for task in tutorial_task_journal:
		tutorial_task_journal[task] = TUTORIAL_TASK_STATE.NOT_YET
	tutorial_task_journal[TUTORIAL_TASKS.GAME_INTRODUCED] = TUTORIAL_TASK_STATE.READY

func ready_for_tutorial_to_conclude() -> bool:
	return tutorial_task_journal[TUTORIAL_TASKS.SELECT_CHARM] != TUTORIAL_TASK_STATE.NOT_YET

func tutorial_can_draw_action_cards() -> bool:
	return tutorial_task_journal[TUTORIAL_TASKS.PLAYER_USE_ACTION] != TUTORIAL_TASK_STATE.NOT_YET

func _on_player_event_tutorial(event: String):
	if !tutorial_active: return
	
	if event == "played_row":
		set_tutorial_task_state_if_introduced(TUTORIAL_TASKS.PLAY_ROW, TUTORIAL_TASK_STATE.COMPLETED)
	if event == "played_col":
		set_tutorial_task_state_if_introduced(TUTORIAL_TASKS.PLAY_COL, TUTORIAL_TASK_STATE.COMPLETED)
	if event == "player_hurt":
		set_tutorial_task_state_if_introduced(TUTORIAL_TASKS.PLAYER_HURT, TUTORIAL_TASK_STATE.COMPLETED)
	if event == "enemy_hurt":
		set_tutorial_task_state_if_introduced(TUTORIAL_TASKS.HURT_ENEMY, TUTORIAL_TASK_STATE.COMPLETED)
	if event == "action_card":
		set_tutorial_task_state_if_introduced(TUTORIAL_TASKS.PLAYER_USE_ACTION, TUTORIAL_TASK_STATE.COMPLETED)
	if event == "hit_black_jack":
		set_tutorial_task_state_if_introduced(TUTORIAL_TASKS.HIT_BLACK_JACK, TUTORIAL_TASK_STATE.COMPLETED)
	if event == "hit_bust":
		set_tutorial_task_state_if_introduced(TUTORIAL_TASKS.HIT_BUST, TUTORIAL_TASK_STATE.COMPLETED)
	if event == "push_edge":
		set_tutorial_task_state_if_introduced(TUTORIAL_TASKS.PUSH_EDGE, TUTORIAL_TASK_STATE.COMPLETED)
	#if event == "select_charm":
		#set_tutorial_task_state_if_introduced(TUTORIAL_TASKS.SELECT_CHARM, TUTORIAL_TASK_STATE.COMPLETED)

var current_monster: MonsterData = null

func select_standard_monster():
	current_monster = MONSTER_POOL.get_random_standard()

func select_elite_monster():
	current_monster = MONSTER_POOL.get_random_elite()

func select_boss_monster():
	current_monster = MONSTER_POOL.get_random_boss()



# Reset to game start
func reset_run() -> void:
	owned_charms = []

	reset_all_tutorial_tasks()
	tutorial_active = tutorial_setting
	
	current_monster = null

	player_max_sanity = BASE_MAX_SANITY
	player_current_sanity = BASE_MAX_SANITY
	SecretStrikeCharm.is_used = false
	LastStandCharm.is_used = false
	CommunityInvestmentCharm.turns = 0
	


func _filter_damage_through_charms(raw_damage: int):
	var final_damage = raw_damage
	
	var current_scene = get_tree().current_scene
	if current_scene:
		var charm_holder = get_tree().get_first_node_in_group("CharmHolder")
		if charm_holder and "charms_instantiated" in charm_holder:
			for charm in charm_holder.charms_instantiated:
				if charm.ability_script and charm.ability_script.has_method("modifies_incoming_damage"):
					var calculated_damage = charm.ability_script.modifies_incoming_damage(final_damage)
					
					if final_damage != calculated_damage:
						charm.flash_activation()
					final_damage = calculated_damage
	return final_damage

func _check_charms_activate_from_damage():
	var current_scene = get_tree().current_scene
	if current_scene:
		var charm_holder = get_tree().get_first_node_in_group("CharmHolder")
		if charm_holder and "charms_instantiated" in charm_holder:
			for charm in charm_holder.charms_instantiated:
				if charm.ability_script and charm.ability_script.has_method("check_activation_on_sanity_loss"):
					if charm.ability_script.check_activation_on_sanity_loss():
						charm.flash_activation()
