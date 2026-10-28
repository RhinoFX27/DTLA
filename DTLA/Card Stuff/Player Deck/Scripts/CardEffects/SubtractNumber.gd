extends Node

func trigger_ability(card):
	if card.get_node("Rank").text == "A":
		card.get_node("Rank").text = "K"
		card.card_value = 10
	elif card.get_node("Rank").text == "K":
		card.get_node("Rank").text = "Q"
	elif card.get_node("Rank").text == "Q":
		card.get_node("Rank").text = "J"
	elif card.get_node("Rank").text == "J":
		card.get_node("Rank").text = "10"
	else:
		card.card_value -= 1
		card.get_node("Rank").text = str(card.card_value)
