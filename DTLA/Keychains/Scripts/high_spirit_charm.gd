extends Node

const SANITY_THRESHOLD = 85
const BONUS_DAMAGE = 2

func  trigger_ability(line_scored):
	if GlobalRunManager.player_current_sanity < SANITY_THRESHOLD:
		return 0
	else:
		return BONUS_DAMAGE
