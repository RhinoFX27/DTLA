extends Node

func trigger_ability(main_scene_reference):
	main_scene_reference.start_timer(0.25)
	main_scene_reference.draw_card()
	main_scene_reference.start_timer(0.25)
	main_scene_reference.draw_card()
