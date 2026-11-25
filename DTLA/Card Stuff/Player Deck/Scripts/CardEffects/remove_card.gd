
func trigger_ability(target_card):
	target_card.card_in_slot = false
	target_card.card_in_slot_info.queue_free()
	target_card.card_in_slot_info = null
