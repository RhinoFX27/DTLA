extends Node
class_name SecretStrikeCharm

static var is_used = false

const CHANCE = 0.02
const BONUS_DAMAGE = 30

func  trigger_ability(line_scored):
	if is_used:
		return 0
	if randf() < CHANCE:
		is_used = true
		return BONUS_DAMAGE
	return 0
