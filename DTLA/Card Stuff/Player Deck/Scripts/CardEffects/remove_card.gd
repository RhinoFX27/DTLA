
func trigger_ability(target_card, main_scene_reference):
	target_card.card_in_slot = false
	target_card.card_in_slot_info.queue_free()
	target_card.card_in_slot_info = null
