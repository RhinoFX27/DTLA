extends EncounterController

func _ready() -> void:
	if is_instance_valid(fight_scene):
		fight_scene.queue_free()
	
	# Execute immediately on room load
	if config and not config.instant_event_dialogue.is_empty():
		#await get_tree().process_frame
		
		get_parent().playing_dialogue = true
		get_parent().is_game_over_sequence_active = true # Send back to map on finish
		dialogue_player.start_dialogue(config.instant_event_dialogue)
	else:
		push_error("EventController initialized but instant_event_dialogue config path is empty!")
