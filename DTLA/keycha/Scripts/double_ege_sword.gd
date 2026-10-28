extends Node


func  trigger_ability(line_scored):
	var damage_modifier = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		damage_modifier +=3
	
	return damage_modifier
# a way to make me affect the sanity 
