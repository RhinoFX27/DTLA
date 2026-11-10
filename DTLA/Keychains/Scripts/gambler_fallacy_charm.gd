extends Node

const ROOM_DAMAGE_AMOUNT = 5
const ROOM_SANITY_PENALTY = 3
const BLACKJACK_BONUS_DAMAGE = 3
const BLACKJACK_SANITY_PENALTY = 1

const ROOM_DAMAGE_CHANCE = 0.25
const ROOM_SANITY_CHANCE = 0.1
const BLACKJACK_DAMAGE_CHANCE = 0.25
const BLACKJACK_SANITY_CHANCE = 0.1

func activate_on_enter_room(game_manager = null):
	if not game_manager:
		return false
	var had_effect_flag = false
	if randf() < ROOM_DAMAGE_CHANCE:
		game_manager.deal_damage_to_enemy_direct(ROOM_DAMAGE_AMOUNT)
		had_effect_flag = true
	if randf() < ROOM_SANITY_CHANCE:
		GlobalRunManager.player_current_sanity -= ROOM_SANITY_PENALTY
		had_effect_flag = true
	return had_effect_flag


func trigger_ability(line_scored):
	var damage_modifier = 0
	
	if randf() < BLACKJACK_DAMAGE_CHANCE:
		damage_modifier += BLACKJACK_BONUS_DAMAGE
	
	if randf() < BLACKJACK_SANITY_CHANCE:
		GlobalRunManager.player_current_sanity -= BLACKJACK_SANITY_PENALTY
	
	return damage_modifier
