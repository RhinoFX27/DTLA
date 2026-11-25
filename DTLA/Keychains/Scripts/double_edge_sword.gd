extends Node

const SANITY_PENALTY = 2

func  trigger_ability(line_scored):
	var damage_modifier = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		damage_modifier += 3
	
	GlobalRunManager.player_current_sanity -= SANITY_PENALTY
	
	return damage_modifier
