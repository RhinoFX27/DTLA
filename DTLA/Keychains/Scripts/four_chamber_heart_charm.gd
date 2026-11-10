extends Node


func trigger_ability(line_scored):
	var damage_modifier = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		if point.card_in_slot_info.card_value == 4 and point.card_in_slot_info.card_suit == "Heart":
			GlobalRunManager.player_current_sanity += 10
	
	return damage_modifier
