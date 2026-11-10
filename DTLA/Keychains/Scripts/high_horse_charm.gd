extends Node

const HIGH = [8, 9, 10]

func trigger_ability(line_scored):
	var damage_modifier = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		if point.card_in_slot_info.card_value in HIGH:
			damage_modifier += 1
	
	return damage_modifier
