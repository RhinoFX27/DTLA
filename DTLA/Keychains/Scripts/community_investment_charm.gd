extends Node
class_name CommunityInvestmentCharm

const TURNS_FOR_BOOST = 3
const SANITY_MAX_INCREASE = 3
const SANITY_RESTORE = 3

static var turns = 0


func activate_on_enter_room(game_manager = null):
	turns += 1
	
	if turns == TURNS_FOR_BOOST:
		turns = 0
		GlobalRunManager.player_max_sanity += SANITY_MAX_INCREASE
		GlobalRunManager.player_current_sanity += SANITY_RESTORE
		return true
	
	return false
