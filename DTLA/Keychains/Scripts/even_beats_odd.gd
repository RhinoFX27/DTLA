extends Node

const EVEN = ["2","4","6","8","10"]
const ODD = ["A","3","5","7","9"]

const DAMAGE_PENALTY = 1
const DAMAGE_BONUS = 2

func trigger_ability(line_scored):
	var damage_modifier = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		if EVEN.has(point.card_in_slot_info.get_node("Rank").text):
			damage_modifier += DAMAGE_BONUS
		
		elif ODD.has(point.card_in_slot_info.get_node("Rank").text):
			damage_modifier -= DAMAGE_PENALTY
	
	return damage_modifier
