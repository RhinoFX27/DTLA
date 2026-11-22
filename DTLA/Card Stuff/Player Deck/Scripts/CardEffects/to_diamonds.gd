extends Node

func trigger_ability(target_card, main_scene_reference):
	main_scene_reference.change_card_suit(target_card.card_in_slot_info, "Diamond")
