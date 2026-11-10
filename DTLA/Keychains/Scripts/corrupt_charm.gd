extends Node


const DAMAGE_PER = 1
const PER_SANITY = 10


func activate_on_enter_room(game_manager = null):
	if game_manager:
		var missing_sanity : float = GlobalRunManager.player_max_sanity - GlobalRunManager.player_current_sanity
		var sanity_force : int = floor(missing_sanity / PER_SANITY)
		game_manager.deal_damage_to_enemy_direct(sanity_force * DAMAGE_PER)
		return true
	return false
