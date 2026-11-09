extends Node

const MIDDLE = ["5","6","7"]

func trigger_ability(line_scored):
	var damage_modifier = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		if MIDDLE.has(point.card_in_slot_info.get_node("Rank").text):
			damage_modifier += 1
	
	return damage_modifier
