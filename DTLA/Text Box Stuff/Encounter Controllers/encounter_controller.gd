extends Node
class_name EncounterController

var fight_scene: Node
var dialogue_player: Node
var config: CombatDialogueConfig

func can_play_dialogue() -> bool:
	if not is_instance_valid(fight_scene) or not is_instance_valid(dialogue_player) or not config:
		return false
	return not get_parent().playing_dialogue

func should_trigger(flag_name: String, file_path: String, stat_condition_met: bool) -> bool:
	var already_triggered: bool = self.get(flag_name)
	return not already_triggered and not file_path.is_empty() and stat_condition_met

func trigger_dialogue(file_path: String, flag_name: String) -> void:
	self.set(flag_name, true)
	get_parent().playing_dialogue = true
	dialogue_player.start_dialogue(file_path)
