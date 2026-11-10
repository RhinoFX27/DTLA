extends Node

const DAMAGE_BONUS_BLACKJACK = 1
const DAMAGE_BONUS_ENTER = 5
const RESTORE_AMOUNT = 3
const MAX_SANITY_LOSS_ENTER = 2

func trigger_ability(line_scored):
	return DAMAGE_BONUS_BLACKJACK

func activate_on_enter_room(game_manager = null):
	GlobalRunManager.player_max_sanity -= MAX_SANITY_LOSS_ENTER
	GlobalRunManager.player_current_sanity += RESTORE_AMOUNT
	if game_manager:
		game_manager.deal_damage_to_enemy_direct(DAMAGE_BONUS_ENTER)
		return true
	return false
