extends Node

const MIDDLE = [5, 6, 7]

func trigger_ability(line_scored):
	var damage_modifier = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		if point.card_in_slot_info.card_value in MIDDLE:
			damage_modifier += 1
	
	return damage_modifier
