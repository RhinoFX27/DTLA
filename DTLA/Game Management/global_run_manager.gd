extends Node

signal sanity_changed()
signal sanity_lost(amount: int)

## Permanent player inventory for the current run
var owned_charms: Array[String] = ["Royalty Edged", "Odd Beats Even"]

## Permanent player stats that persist across rooms
var player_max_sanity: int = 100
var player_current_sanity: int = 100:
	set(value):
		var clamped_value = clamp(value, 0, player_max_sanity)
		var change = clamped_value - player_current_sanity
		player_current_sanity = clamped_value
		sanity_changed.emit()
		if change < 0:
			sanity_lost.emit(abs(change))

## Reset this whenever starting a brand new run/game
func reset_run() -> void:
	owned_charms = ["Royalty Edged", "Odd Beats Even"]
	player_current_sanity = player_max_sanity
