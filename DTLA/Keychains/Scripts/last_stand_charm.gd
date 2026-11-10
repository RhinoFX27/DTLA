extends Node
class_name LastStandCharm

const ACTIVATE_THRESHOLD = 20
const RESTORE_AMOUNT = 30
static var is_used = false

func check_activation_on_sanity_loss():
	if is_used:
		return false
	if GlobalRunManager.owned_charms.has("Last Stand"):
		if GlobalRunManager.player_current_sanity < ACTIVATE_THRESHOLD:
			GlobalRunManager.player_current_sanity += RESTORE_AMOUNT
			is_used = true
			print("Last Stand!")
			return true
