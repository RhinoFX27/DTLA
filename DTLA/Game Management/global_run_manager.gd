extends Node

signal sanity_changed()
signal sanity_lost(amount: int)

const BASE_MAX_SANITY = 100
const MONSTER_POOL = preload("res://Enemy/Scripts/monster_database.gd")

# Player inventory for the current run
var owned_charms: Array[String] = []

# Player stats that persist across rooms
var player_max_sanity: int = BASE_MAX_SANITY
var player_current_sanity: int = BASE_MAX_SANITY:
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
		_check_charms_activate_from_damage()
		sanity_changed.emit()

var current_monster: MonsterData = null

func select_standard_monster():
	current_monster = MONSTER_POOL.get_random_standard()

func select_elite_monster():
	current_monster = MONSTER_POOL.get_random_elite()


# Reset to game start
func reset_run() -> void:
	owned_charms = []
	current_monster = null
	player_max_sanity = BASE_MAX_SANITY
	player_current_sanity = BASE_MAX_SANITY
	SecretStrikeCharm.is_used = false
	LastStandCharm.is_used = false
	CommunityInvestmentCharm.turns = 0
	


func _filter_damage_through_charms(raw_damage: int):
	var final_damage = raw_damage
	
	var current_scene = get_tree().current_scene
	if current_scene:
		var charm_holder = get_tree().get_first_node_in_group("CharmHolder")
		if charm_holder and "charms_instantiated" in charm_holder:
			for charm in charm_holder.charms_instantiated:
				if charm.ability_script and charm.ability_script.has_method("modifies_incoming_damage"):
					var calculated_damage = charm.ability_script.modifies_incoming_damage(final_damage)
					
					if final_damage != calculated_damage:
						charm.flash_activation()
					final_damage = calculated_damage
	return final_damage

func _check_charms_activate_from_damage():
	var current_scene = get_tree().current_scene
	if current_scene:
		var charm_holder = get_tree().get_first_node_in_group("CharmHolder")
		if charm_holder and "charms_instantiated" in charm_holder:
			for charm in charm_holder.charms_instantiated:
				if charm.ability_script and charm.ability_script.has_method("check_activation_on_sanity_loss"):
					if charm.ability_script.check_activation_on_sanity_loss():
						charm.flash_activation()
