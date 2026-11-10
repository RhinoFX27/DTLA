extends Node

const MAX_SANITY_PER = 3

func trigger_ability(line_scored):
	var max_increase = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		if point.card_in_slot_info.card_value == 3 and point.card_in_slot_info.card_suit == "Club":
			max_increase += MAX_SANITY_PER
	
	GlobalRunManager.player_max_sanity += max_increase
	return 0
