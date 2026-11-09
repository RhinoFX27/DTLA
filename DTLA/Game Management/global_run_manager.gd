extends Node

## Permanent player inventory for the current run
var owned_charms: Array[String] = ["Royalty Edged", "Odd Beats Even"]

## Permanent player stats that persist across rooms
var player_max_sanity: int = 100
var player_current_sanity: int = 100

## Reset this whenever starting a brand new run/game
func reset_run() -> void:
	owned_charms = ["Royalty Edged", "Odd Beats Even"]
	player_current_sanity = player_max_sanity
