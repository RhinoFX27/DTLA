extends CanvasLayer

const REWARD_OPTION_SCENE = preload("res://Keychains/Scenes/charm_reward_option.tscn")
const HANDS_OVERLAY_SCENE = preload("res://Keychains/Scenes/Overlay/creepy_hands_overlay.tscn")

@onready var options_container: HBoxContainer = $Control/HBoxContainer
@onready var charm_database = load("res://Keychains/Scripts/charm_database.gd")
var charm_holder: Node2D = null

func _ready() -> void:
	process_mode = PROCESS_MODE_WHEN_PAUSED
	get_tree().paused = true

# Sets up screen with 2 or 3 charm options
func setup_rewards(number_of_options: int = 3) -> void:
	# Clear out any old UI nodes
	for child in options_container.get_children():
		child.queue_free()
		
	var available_pool = _get_unowned_charms()
	
	# Select up to several of the remaining number of unowned charms
	var options_count = min(number_of_options, available_pool.size())
	if options_count == 0:
		push_warning("No unowned charms left to offer the player!")
		close_screen()
		return
	available_pool.shuffle()
	var selected_charms = available_pool.slice(0, options_count)
	
	# Instantiate each option panel
	for charm_name in selected_charms:
		var option_instance = REWARD_OPTION_SCENE.instantiate()
		options_container.add_child(option_instance)
		option_instance.initialize_option(charm_name, self)
		
		var overlay_scene = HANDS_OVERLAY_SCENE.instantiate()
		option_instance.add_child(overlay_scene)

# returns list of database keys that the player does not have yet
func _get_unowned_charms() -> Array:
	if GlobalRunManager.tutorial_active:
		GlobalRunManager.tutorial_active = false
		GlobalRunManager.player_current_sanity = GlobalRunManager.player_max_sanity
		return ["Odd Beats Even", "Even Beats Odd"]
	var unowned = []
	var all_charms = charm_database.BATTLE_CHARMS.keys()
	var owned_charms = GlobalRunManager.owned_charms
		
	for charm in all_charms:
		if not owned_charms.has(charm):
			unowned.append(charm)
			
	return unowned

# Callback triggered when one of the cards is clicked
func select_charm(charm_name: String) -> void:
	GlobalRunManager.owned_charms.append(charm_name)
	close_screen()

func close_screen() -> void:
	get_tree().paused = false
	queue_free()
