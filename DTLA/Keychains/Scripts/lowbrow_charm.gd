extends Node

const LOW = ["2","3","4"]

func trigger_ability(line_scored):
	var damage_modifier = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		if LOW.has(point.card_in_slot_info.get_node("Rank").text):
			damage_modifier += 1
	
	return damage_modifier
