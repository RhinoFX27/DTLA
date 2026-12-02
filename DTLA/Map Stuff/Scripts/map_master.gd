extends Node2D
class_name MapMaster

# Room Type, if more room types are added, make sure that BOSS and EXPLORED tags stay in the rightmost space
# the NONE room type must remain at index 0
enum RType {NONE, COMBAT, E_COMBAT, EVENT, BOSS, EXPLORED, TUTORIAL}

# Paths to floor layout scenes {FloorID, Path}
var layout_dict: Dictionary[int, String] = {
	1 : "res://Map Stuff/Scenes/playtest_layout.tscn", # Playtest Layout
}

# Weights for how common a RType is chosen, weights adding too 100 are represented as percents
var layout_weights: Dictionary[RType, int] = {
	RType.COMBAT : 50,
	RType.EVENT : 30,
	RType.E_COMBAT : 20
}

var current_harness_inst

# Debug Lable/Button
@onready var label: Label = $Label
@onready var button: Button = $Button
var test_harness : PackedScene = preload("res://test_first_scene.tscn")

@onready var player_star: PlayerStar = $PlayerStar

var curr_room: MapRoom
var curr_layout: Node2D
var rng := RandomNumberGenerator.new()
var control_lock: bool = true

# For Debug purposes, randomly loads a possible layout off opening the scene
func _ready() -> void:
	GlobalRunManager.reset_run()
	var init_layout: int = randi_range(1, layout_dict.size())
	
	label.visible = false
	button.visible = false
	player_star.visible = false
	
	spawnLayout(init_layout)

# Spawns new floor layout from "layout_dict" from FloorID
func spawnLayout(room_id: int) -> void:
	var scene_path: String = layout_dict[room_id]
	var layout_scene: PackedScene = load(scene_path)
	var scene := layout_scene.instantiate()
	
	add_child(scene)
	
	curr_layout = scene
	
	var sprite: Sprite2D = scene.get_node("FloorPlan")
	var init_apex: ApexNode = scene.get_node("ApexNodes/Apex1")
	
	player_star.global_position = init_apex.global_position
	player_star.curr_apex = init_apex
	player_star.apex_bank = scene.get_node("ApexNodes").get_children()
	player_star.visible = true
	
	# Randomly asign room types to existing rooms, scales to added types automatically
	var needs_set_tutorial_room = false
	if GlobalRunManager.tutorial_active:
		needs_set_tutorial_room = true
	for child in sprite.get_children():
		if child.room_type == RType.NONE:
			if needs_set_tutorial_room:
				child.room_type = RType.TUTORIAL
				needs_set_tutorial_room = false
			else:
				child.room_type = get_room()
			
		update_room_visuals(child)
		child.room_name = child.get_name()
		child.roomClicked.connect(_on_room_clicked)
		
		
	control_lock = false

# Updates icon texture for a specified room based on assigned RType
func update_room_visuals(room: MapRoom) -> void:
	match room.room_type:
		RType.COMBAT:
			room.room_icon = load("res://Map Stuff/Sprites/combat_icon.svg")
		RType.E_COMBAT:
			room.room_icon = load("res://Map Stuff/Sprites/elite_icon.svg")
		RType.EVENT:
			room.room_icon = load("res://Map Stuff/Sprites/event_icon.svg")
		RType.BOSS:
			room.room_icon = load("res://Map Stuff/Sprites/boss_icon.svg")
		RType.EXPLORED:
			room.room_icon = load("res://Map Stuff/Sprites/explored_icon.svg")
		RType.TUTORIAL:
			room.room_icon = load("res://Map Stuff/Sprites/tutorial_icon.svg")
		_:
			room.room_icon = null
	
	room.icon_holder.texture = room.room_icon
	room.icon_holder.scale = Vector2(3,3)
	
# Helper function to assign RTypes
func get_room() -> RType:
	rng.randomize()
	
	var weighted_sum: int = 0
	
	for n in layout_weights:
		weighted_sum += layout_weights[n]
	
	var type := rng.randi_range(0, weighted_sum)
	
	for n in layout_weights:
		if type <= layout_weights[n]:
			return n
		type -= layout_weights[n]
	
	return RType.NONE

# Reciving Function for layout rooms being clicked; Adjust function as needed (Scene shifts, etc.)
func _on_room_clicked(room: MapRoom, room_type: RType, apex: ApexNode) -> void:
	if control_lock:
		return
	
	curr_room = room
	control_lock = true
	
	var room_dialogue_config = CombatDialogueConfig.new()
	var inst = test_harness.instantiate()
	current_harness_inst = inst
	
	room_dialogue_config = get_random_config(room_type)
	
	match room_type:
		RType.COMBAT:
			label.text = "This is a combat room! Lucky you, there's nothing to fight yet ;3"
			inst.controller_script = preload("res://Text Box Stuff/Encounter Controllers/standard_combat_controller.gd")
		RType.E_COMBAT:
			label.text = "Pretend I have horns for the elite =:3"
			inst.controller_script = preload("res://Text Box Stuff/Encounter Controllers/elite_combat_controller.gd")
		RType.EVENT:
			label.text = "A whole slew of things could happen here! For now... you get me :3"
			inst.controller_script = preload("res://Text Box Stuff/Encounter Controllers/event_controller.gd")
		RType.BOSS:
			label.text = "The boss is me! Rawr >:3"
		RType.TUTORIAL:
			inst.controller_script = preload("res://Text Box Stuff/Encounter Controllers/tutorial_controller.gd")
	
	# Move player outside the room, then inside the room
	await player_star.move_star(room, "Outer")
	await room.open_door()
	await player_star.move_star(room, "Inner")
	
	player_star.visible = false
	
	# Tween to animate Map closing / shrinking down
	await tween_map("Shrink")
	
	#label.visible = true # CHANGES FOR PLAYTEST
	#button.visible = true
	
	inst.dialogue_config = room_dialogue_config
	inst.encounter_finished.connect(_on_encounter_resolved)
	add_child(inst)
	
	$Camera2D.position = Vector2(960, 540)

func get_random_config(type: RType) -> CombatDialogueConfig:
	var config = CombatDialogueConfig.new()
	
	match (type):
		RType.TUTORIAL:
			config = load("res://Text Box Stuff/StoryRoomConfigs/TutorialConfig.tres")
		RType.COMBAT:
			config.completion_reward = CombatDialogueConfig.RewardType.NONE
			var i = randi_range(1, 2)
			if i == 1:
				config.enemy_hurt_dialogue = "res://Text Box Stuff/Dialogue Files/test6.json"
				config.enemy_dead_dialogue = "res://Text Box Stuff/Dialogue Files/test7.json"
				config.low_sanity_dialogue = "res://Text Box Stuff/Dialogue Files/test5.json"
				config.player_dead_dialogue = "res://Text Box Stuff/Dialogue Files/test8.json"
			else:
				config.enemy_hurt_dialogue = "res://Text Box Stuff/Dialogue Files/enemy_basic_hurt_variation1.json"
				config.enemy_dead_dialogue = "res://Text Box Stuff/Dialogue Files/enemy_basic_defeat_variation1.json"
				config.low_sanity_dialogue = "res://Text Box Stuff/Dialogue Files/player_low_sanity_variation1.json"
				config.player_dead_dialogue = "res://Text Box Stuff/Dialogue Files/player_defeat_variation1.json"
				config.low_sanity_threshold = 90
		RType.E_COMBAT:
			config.completion_reward = CombatDialogueConfig.RewardType.ELITE_CHARM
			config.enemy_hurt_dialogue = "res://Text Box Stuff/Dialogue Files/enemy_elite_hurt_variation1.json"
			config.enemy_dead_dialogue = "res://Text Box Stuff/Dialogue Files/enemy_elite_defeat_variation1.json"
			config.low_sanity_dialogue = "res://Text Box Stuff/Dialogue Files/player_low_sanity_variation1.json"
			config.player_dead_dialogue = "res://Text Box Stuff/Dialogue Files/player_defeat_variation2.json"
			config.enemy_first_time_dialogue = "res://Text Box Stuff/Dialogue Files/enemy_elite_intro_variation1.json"
			config.critical_sanity_dialogue = "res://Text Box Stuff/Dialogue Files/player_critical_sanity_variation1.json"
		RType.EVENT:
			config.completion_reward = CombatDialogueConfig.RewardType.STANDARD_CHARM
			config.instant_event_dialogue = "res://Text Box Stuff/Dialogue Files/test1.json"
		RType.BOSS:
			config.completion_reward = CombatDialogueConfig.RewardType.BOSS_REWARD
	return config

func _on_encounter_resolved() -> void:
	var active_config = current_harness_inst.dialogue_config
	if active_config:
		match active_config.completion_reward:
			CombatDialogueConfig.RewardType.STANDARD_CHARM:
				_spawn_charm_reward_screen(2)
			CombatDialogueConfig.RewardType.ELITE_CHARM:
				_spawn_charm_reward_screen(3)
			CombatDialogueConfig.RewardType.BOSS_REWARD:
				_spawn_charm_reward_screen(4)
	
	$Camera2D.position = Vector2.ZERO
	if curr_room:
		curr_room.room_type = RType.EXPLORED
		update_room_visuals(curr_room)
	
	label.visible = false
	button.visible = false
	
	await tween_map("Grow")
	
	# Move player star back out of the current room
	player_star.visible = true
	
	await player_star.move_star(curr_room, "Outer")
	await curr_room.close_door()
	
	curr_room = null
	current_harness_inst = null
	control_lock = false

func _spawn_charm_reward_screen(options_count: int) -> void:
	var card_holder = current_harness_inst.get_node_or_null("Main_v2/Player Objects/CharmHolder")
	var screen_scene = preload("res://Keychains/Scenes/charm_selection_screen.tscn")
	var screen_instance = screen_scene.instantiate()
	
	add_child(screen_instance)
	screen_instance.setup_rewards(options_count)


# Bebug Button pressed call; brings the map back up
func _on_button_pressed() -> void:
	curr_room.room_type = RType.EXPLORED
	update_room_visuals(curr_room)
	
	label.visible = false
	button.visible = false
	
	await tween_map("Grow")
	
	# Move player star back out of the current room
	player_star.visible = true
	
	await player_star.move_star(curr_room, "Outer")
	await curr_room.close_door()
	
	curr_room = null
	control_lock = false

func tween_map(direction: String):
	var dir: Vector2
	
	match direction:
		"Shrink":
			dir = Vector2.ZERO
		"Grow":
			dir = Vector2.ONE
		_:
			return
	
	var tween: Tween = create_tween()
	
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(curr_layout, "scale", dir, 0.5)
	
	return tween.finished
