extends Node

func trigger_ability(target_slot, main_scene_reference):
	var card = target_slot.card_in_slot_info
	if card.get_node("Rank").text == "K":
		card.get_node("Rank").text = "A"
		card.card_value = 1
	elif card.get_node("Rank").text == "Q":
		card.get_node("Rank").text = "K"
	elif card.get_node("Rank").text == "J":
		card.get_node("Rank").text = "Q"
	elif card.get_node("Rank").text == "10":
		card.get_node("Rank").text = "J"
	else:
		card.card_value += 1
		card.get_node("Rank").text = str(card.card_value)
