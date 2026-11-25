extends Node

func trigger_ability(main_scene_reference):
	main_scene_reference.turns_of_invuln += 1
	print(main_scene_reference.turns_of_invuln)
