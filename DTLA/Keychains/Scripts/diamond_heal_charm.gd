extends Node

func trigger_ability(line_scored):
	var heal_amount = 0
	for point in line_scored:
		if !point.card_in_slot:
			continue
		if point.card_in_slot_info.card_suit == "Diamond":
			heal_amount += 1
	GlobalRunManager.player_current_sanity += heal_amount
	return 0
