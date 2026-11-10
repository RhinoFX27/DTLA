extends Node

const DAMAGE_PER = 1
const PER_SANITY = 8

func trigger_ability(line_scored):
	var missing_sanity : float = GlobalRunManager.player_max_sanity - GlobalRunManager.player_current_sanity
	var sanity_force : int = floor(missing_sanity / PER_SANITY)
	var damage_modifier = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		if point.card_in_slot_info.card_value == 8 and point.card_in_slot_info.card_suit == "Spade":
			damage_modifier += sanity_force * DAMAGE_PER

	return damage_modifier
