extends Node

const face=["K","Q","J"]
var timer= 3

const DAMAGE_BONUS = 3

func trigger_ability(line_scored):
	var damage_modifier = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		if (face.has(point.card_in_slot_info.get_node("Rank").text) && timer != 0):
			damage_modifier += DAMAGE_BONUS 
			timer -= 1
	return damage_modifier
