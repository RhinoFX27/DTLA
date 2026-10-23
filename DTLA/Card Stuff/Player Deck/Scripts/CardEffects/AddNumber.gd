extends Node


func trigger_ability(card):
	if card.get_node("Rank").text == "King":
		card.get_node("Rank").text = "A"
		card.card_value = 1
	elif card.get_node("Rank").text == "Queen":
		card.get_node("Rank").text = "King"
	elif card.get_node("Rank").text == "Jack":
		card.get_node("Rank").text = "Queen"
	elif card.get_node("Rank").text == "10":
		card.get_node("Rank").text = "Jack"
	else:
		card.card_value += 1
		card.get_node("Rank").text = str(card.card_value)
