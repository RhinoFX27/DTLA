extends Node

const REDUCTION = 1
const RESTORE_AMOUNT = 5

func modifies_incoming_damage(incoming_damage: int):
	return max(1, incoming_damage - REDUCTION)

func activate_on_enter_room(game_manager = null):
	GlobalRunManager.player_current_sanity += RESTORE_AMOUNT
	return true
