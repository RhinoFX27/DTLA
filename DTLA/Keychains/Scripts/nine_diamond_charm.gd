extends Node

const DAMAGE = 3
const SANITY_RECOVER = 3

func trigger_ability(line_scored):
	var damage_modifier = 0
	var sanity_amount = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		if point.card_in_slot_info.card_value == 9 and point.card_in_slot_info.card_suit == "Diamond":
			sanity_amount += SANITY_RECOVER
			damage_modifier += DAMAGE
	if sanity_amount > 0:
		GlobalRunManager.player_current_sanity += sanity_amount
	return damage_modifier
