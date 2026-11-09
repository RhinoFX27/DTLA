extends Node


func trigger_ability(line_scored):
	var damage_modifier = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		if point.card_in_slot_info.card_value == 4 and point.card_in_slot_info.card_suit == "Heart":
			damage_modifier += 50 # change this to heal sanity
	
	return damage_modifier
