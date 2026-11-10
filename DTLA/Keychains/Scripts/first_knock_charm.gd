extends Node


const DAMAGE_AMOUNT = 10


func activate_on_enter_room(game_manager = null):
	if game_manager:
		game_manager.deal_damage_to_enemy_direct(DAMAGE_AMOUNT)
		return true
	return false
