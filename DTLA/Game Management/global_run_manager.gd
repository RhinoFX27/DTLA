extends Node

signal sanity_changed()
signal sanity_lost(amount: int)

# Player inventory for the current run
var owned_charms: Array[String] = []

# Player stats that persist across rooms
var player_max_sanity: int = 100
var player_current_sanity: int = 100:
	set(value):
		var change = value - player_current_sanity
		if change < 0:
			var raw_damage = abs(change)
			var mitigated_damage = _filter_damage_through_charms(raw_damage)
			value = clamp(player_current_sanity - mitigated_damage, 0, player_max_sanity)
			sanity_lost.emit(mitigated_damage)
		else:
			value = clamp(value, 0, player_max_sanity)
		
		player_current_sanity = value
		sanity_changed.emit()


# Reset to game start
func reset_run() -> void:
	owned_charms = ["Gambler's Fallacy"]
	player_max_sanity = 100
	player_current_sanity = player_max_sanity
	

func _filter_damage_through_charms(raw_damage: int):
	var final_damage = raw_damage
	
	var current_scene = get_tree().current_scene
	if current_scene:
		var charm_holder = get_tree().get_first_node_in_group("CharmHolder")
		if charm_holder and "charms_instantiated" in charm_holder:
			for charm in charm_holder.charms_instantiated:
				if charm.ability_script and charm.ability_script.has_method("modifies_incoming_damage"):
					final_damage = charm.ability_script.modifies_incoming_damage(final_damage)
					
	return final_damage
