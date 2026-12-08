extends Node2D
class_name MapMaster

# Room Type, if more room types are added, make sure that BOSS and EXPLORED tags stay in the rightmost space
# the NONE room type must remain at index 0
enum RType {NONE, COMBAT, E_COMBAT, EVENT, TUTORIAL, BOSS, INFECTED, EXPLORED}


# Icon Preloads
const ICONS: Dictionary[RType, Resource] = {
	RType.COMBAT: preload("res://Map Stuff/Sprites/Icons/combat_icon.svg"),
	RType.E_COMBAT: preload("res://Map Stuff/Sprites/Icons/elite_icon.svg"),
	RType.EVENT: preload("res://Map Stuff/Sprites/Icons/event_icon.svg"),
	RType.BOSS: preload("res://Map Stuff/Sprites/Icons/boss_icon.svg"),
	RType.INFECTED: preload("res://Map Stuff/Sprites/Icons/infected_icon.svg"),
	RType.EXPLORED: preload("res://Map Stuff/Sprites/Icons/explored_icon.svg"),
}

# Paths to floor layout scenes {ID, Path}
const LAYOUTS: Dictionary[int, String] = {
	1 : "res://Map Stuff/Scenes/layout_1.tscn", 
}

# Paths to floor backgrounds {ID, Path}
const BACKGROUNDS: Dictionary[int, String] = {
	1: "res://Map Stuff/Scenes/Backgrounds/map_background_1.tscn"
}

# Room types that can be chosen for RANDOM Infection
const INFECTABLE: Array[RType] = [RType.COMBAT, RType.EVENT, RType.E_COMBAT]

@onready var player_star: PlayerStar = $PlayerStar
@onready var scene_cam: Camera2D = $Camera2D
@onready var link_confirmation: ConfirmationDialog = $LinkConfirmation

# Weights for Random room type selection, greater numbers = greater odds
var layout_weights: Dictionary[RType, int] = {
	RType.COMBAT : 50,
	RType.EVENT : 30,
	RType.E_COMBAT : 20,
}

# Debug Harness - REPLACE ON MERGE IF NEEDED
var test_harness : PackedScene = preload("res://test_first_scene.tscn")
var current_harness_int

var room_bank: Array[Node] = []
var inner_room_bank: Array[Node] = []

var curr_room: MapRoom
var curr_layout: Node2D
var curr_background: Background

# Inner Room Vars
var main_room: MapRoom
var in_inner_room: bool = false

# Linked Room Vars
var pending_room: MapRoom
var pending_link_rooms: Array[MapRoom] = []

# Misc Helper Vars
var rng := RandomNumberGenerator.new()
var camera_pos: Vector2 = Vector2.ZERO
var camera_zoom: Vector2 = Vector2.ONE
var control_lock: bool = true

# Elevator Animation Vars
var elevator_room: MapRoom
var elevator_visual: Sprite2D
var elevator_start: Marker2D
var elevator_landing: Marker2D
var elevator_exit: Marker2D

var elevator_player_offset := Vector2(0.0, -20.0)

# On Startup, load an inital scene with background
func _ready() -> void:
	GlobalRunManager.reset_run()
	
	var init_layout: int = randi_range(1, LAYOUTS.size())
	var init_bg: int = randi_range(1, BACKGROUNDS.size())
	var bg: Background = load(BACKGROUNDS[init_bg]).instantiate()
	
	player_star.visible = false
	camera_pos = scene_cam.global_position
	
	add_child(bg)
	curr_background = bg
	
	spawnLayout(init_layout)
	
	link_confirmation.confirmed.connect(_on_link_confirmed)
	link_confirmation.canceled.connect(_on_link_canceled)
	link_confirmation.close_requested.connect(_on_link_canceled)

# ===== Main Functions ===== 

# Spawns new floor layout from "layout_dict" from FloorID and sets up room types
func spawnLayout(floor_id: int) -> void:
	var layout_scene: PackedScene = load(LAYOUTS[floor_id])
	var scene := layout_scene.instantiate()
	
	add_child(scene)
	curr_layout = scene
	
	room_bank = scene.get_node("Rooms").get_children()
	inner_room_bank = scene.get_node("Inner Rooms").get_children()
	
	elevator_room = scene.get_node("ElevatorRoom") as MapRoom
	elevator_visual = elevator_room.get_node("test_elevator") as Sprite2D
	
	elevator_room.icon_holder.z_index = elevator_visual.z_index + 1
	
	elevator_start = scene.get_node("ElevatorStart") as Marker2D
	elevator_landing = scene.get_node("ElevatorLanding") as Marker2D
	elevator_exit = scene.get_node("ElevatorExit") as Marker2D
	
	elevator_room.roomClicked.connect(_on_room_clicked)
	elevator_room.type_changed.connect(update_room_icon)
	
	# Set it as a boss room, but keep it locked initially.
	elevator_room.room_type = RType.BOSS
	update_room_icon(elevator_room)
	elevator_room.click_lock = true
	
	elevator_room.icon_holder.visible = false
	
	var init_apex: ApexNode = scene.get_node("ApexNodes/Apex1")
	
	player_star.global_position = init_apex.global_position
	player_star.curr_apex = init_apex
	player_star.visible = true
	
	# Randomly asign room types to existing rooms, scales to added types automatically

#	var needs_set_tutorial_room = false
#	if GlobalRunManager.tutorial_active:
#		needs_set_tutorial_room = true
#	for child in sprite.get_children():
#		if child.room_type == RType.NONE:
#			if needs_set_tutorial_room:
#				child.room_type = RType.TUTORIAL
#				needs_set_tutorial_room = false
#			else:
#				child.room_type = get_room()
#			
#		update_room_visuals(child)
#		child.room_name = child.get_name()
#		child.roomClicked.connect(_on_room_clicked)
#		
#		
#	control_lock = false
#
## Updates icon texture for a specified room based on assigned RType
#func update_room_visuals(room: MapRoom) -> void:
#	match room.room_type:
#		RType.COMBAT:
#			room.room_icon = load("res://Map Stuff/Sprites/combat_icon.svg")
#		RType.E_COMBAT:
#			room.room_icon = load("res://Map Stuff/Sprites/elite_icon.svg")
#		RType.EVENT:
#			room.room_icon = load("res://Map Stuff/Sprites/event_icon.svg")
#		RType.BOSS:
#			room.room_icon = load("res://Map Stuff/Sprites/boss_icon.svg")
#		RType.EXPLORED:
#			room.room_icon = load("res://Map Stuff/Sprites/explored_icon.svg")
#		RType.TUTORIAL:
#			room.room_icon = load("res://Map Stuff/Sprites/tutorial_icon.svg")
#		_:
#			room.room_icon = null
#	
#	room.icon_holder.texture = room.room_icon
#	room.icon_holder.scale = Vector2(3,3)
#	
## Helper function to assign RTypes
#func get_room() -> RType:
#	rng.randomize()
#	
#	var weighted_sum: int = 0
#	
#	for n in layout_weights:
#		weighted_sum += layout_weights[n]
#	
#	var type := rng.randi_range(0, weighted_sum)
#	
#	for n in layout_weights:
#		if type <= layout_weights[n]:
#			return n
#		type -= layout_weights[n]
#	
#	return RType.NONE
#
## Reciving Function for layout rooms being clicked; Adjust function as needed (Scene shifts, etc.)
#func _on_room_clicked(room: MapRoom, room_type: RType, apex: ApexNode) -> void:

	for room: MapRoom in get_all_rooms():
		room.roomClicked.connect(_on_room_clicked)
		room.type_changed.connect(update_room_icon)
		
		if room.room_type == RType.NONE:
			room.room_type = get_room()
		
		update_room_icon(room)
	
	for room: MapRoom in get_all_rooms():
		for prop: RoomProperty in room.room_properties:
			prop.on_prop_applied(room)
		
	infect_room()
	await play_elevator_intro()
	control_lock = false

# Reciving Function for layout rooms being clicked; Checked if room is Linked beofre procceding
# Calls on_linked_confrimed/cancled if link exists
func _on_room_clicked(room: MapRoom, room_type: RType) -> void:
	if control_lock:
		return
	
	var linked_rooms:= get_linked_rooms(room)
	
	if not linked_rooms.is_empty():
		control_lock = true
		
		pending_room = room
		pending_link_rooms = linked_rooms
		
		var linked_names: PackedStringArray = []
			
		for linked_room: MapRoom in pending_link_rooms:
			linked_names.append(linked_room.name)
		
		link_confirmation.title = "WAIT!"
		
		link_confirmation.dialog_text = (
			"%s and %s are linked!\n\nGoing in will close the other off... are you sure?"
			% [room.name, ", ".join(linked_names)]
		)
		
		link_confirmation.popup_centered()
		return
		
	await enter_room(room)

# Room Transition Code INTO a room, adjusting map state if room is a nested/inner Room
# Adjust Transition to Combat/Boss/Event Scenes as Needed
func enter_room(room: MapRoom, forced_inner: bool = false, forced_parent: MapRoom = null) -> void:
	control_lock = true
	
	if forced_inner:
		in_inner_room = true
		main_room = forced_parent
	else:
		if curr_room and curr_room.get_property(InnerRoomProperty):
			in_inner_room = true
		else:
			in_inner_room = false
		
		if in_inner_room:
			main_room = curr_room
		else:
			main_room = null
	
	curr_room = room
	
	var room_dialogue_config = CombatDialogueConfig.new()
	var inst = test_harness.instantiate()
	current_harness_int = inst
	
	room_dialogue_config = get_random_config(room.room_type)
	
	match room.room_type:
		RType.COMBAT:
			inst.controller_script = preload("res://Text Box Stuff/Encounter Controllers/standard_combat_controller.gd")
		RType.E_COMBAT:
			inst.controller_script = preload("res://Text Box Stuff/Encounter Controllers/elite_combat_controller.gd")
		RType.EVENT:
			inst.controller_script = preload("res://Text Box Stuff/Encounter Controllers/event_controller.gd")
		RType.BOSS:
			label.text = "The boss is me! Rawr >:3"
		RType.TUTORIAL:
			inst.controller_script = preload("res://Text Box Stuff/Encounter Controllers/tutorial_controller.gd")

	
	# Move player outside the room, then inside the room
	await player_star.move_star(room, "Outer", in_inner_room)
	await room.open_door()
	await player_star.move_star(room, "Inner")
	
	player_star.visible = false
	
	# Tween to animate Map closing / shrinking down
	await tween_map("In")
	
	camera_pos = scene_cam.global_position
	camera_zoom = scene_cam.zoom
	
	inst.dialogue_config = room_dialogue_config
	inst.encounter_finished.connect(_on_encounter_resolved)
	add_child(inst)
	
	scene_cam.position = Vector2(960, 540)
	scene_cam.zoom = Vector2.ONE
	curr_background.glow.visible = false

# Room Transition Code OUT of a room, Updates the map after the turn and adjusts map state  
# depending if Inner Rooms exist 
func _on_encounter_resolved() -> void:
	scene_cam.position = camera_pos
	scene_cam.zoom = camera_zoom

	
	var active_config = current_harness_int.dialogue_config
	if active_config:
		match active_config.completion_reward:
			CombatDialogueConfig.RewardType.STANDARD_CHARM:
				_spawn_charm_reward_screen(2)
			CombatDialogueConfig.RewardType.ELITE_CHARM:
				_spawn_charm_reward_screen(3)
			CombatDialogueConfig.RewardType.BOSS_REWARD:
				_spawn_charm_reward_screen(4)
	
	curr_background.glow.visible = true
	
	if in_inner_room:
		pass_turn()
		
		main_room.remove_inner_property_for(curr_room)
		
		var inner_rooms_remain: bool
		
		if main_room.get_property(InnerRoomProperty):
			inner_rooms_remain = true
		else:
			inner_rooms_remain = false
		
		if inner_rooms_remain:
			await tween_map("Snatch")
		else:
			await tween_map("Out")
		
		player_star.visible = true
		
		await player_star.move_star(curr_room, "Outer", true)
		await curr_room.close_door()

		if inner_rooms_remain:
			# Keep the main room active for the remaining inner rooms.
			curr_room = main_room
			in_inner_room = false

			for room in room_bank:
				room.click_lock = true

		else:
			# All inner rooms are complete.
			await player_star.move(main_room.snag_outer)
			player_star.curr_apex = main_room.room_apex
			await main_room.close_door()

			curr_room = null
			main_room = null
			in_inner_room = false

			for room in room_bank:
				room.click_lock = false
	
	elif curr_room.get_property(InnerRoomProperty):
		await tween_map("Snatch")
		pass_turn()
		
		player_star.visible = true
		
		for room in room_bank:
			room.click_lock = true
	else:
		await tween_map("Out")
		pass_turn()
		
		player_star.visible = true
		
		await player_star.move_star(curr_room, "Outer")
		await curr_room.close_door()
		curr_room = null
		
		for room in room_bank:
			room.click_lock = false
		
	
	control_lock = false

# ===== Primary Map Helpers =====

# Called from room type_changed Signal, updates the icon
func update_room_icon(room: MapRoom) -> void:
	room.icon_holder.texture = ICONS.get(room.room_type)

# Upon exiting a room, sets to explored, calls any proprties that have effects on pass turn, infects 2 rooms
func pass_turn() -> void:
	if curr_room:
		curr_room.room_type = RType.EXPLORED
	
	for room in room_bank:
		for prop in room.room_properties:
			prop.on_pass_turn(room)
	
	infect_room()
	infect_room()
	
	check_elevator_unlock()

# Apply the infection property to a random infectable room, will become type INFECTED next turn
func infect_room() -> void:
	var candidates: Array[Node] = []
	for room in room_bank:
		if room.room_type in INFECTABLE and not room.get_property(InfectionProperty):
			candidates.append(room)
	
	if not candidates.is_empty():
		candidates.pick_random().add_property(InfectionProperty.new())

# Changes a specific room to INFECTED, removing any links that exist
func instant_infect(room: MapRoom) -> void:
	if room == null:
		return
	
	for possible_parent: MapRoom in get_all_rooms():
		possible_parent.remove_inner_property_for(room)
	
	room.room_type = RType.INFECTED
	check_elevator_unlock()

# Elevator Intor Animation code
func play_elevator_intro() -> void:
	control_lock = true
	
	player_star.visible = false
	elevator_visual.visible = true
	elevator_room.icon_holder.visible = false
	
	elevator_visual.global_position = elevator_start.global_position
	player_star.global_position = (elevator_start.global_position + elevator_player_offset)
	
	# Show the player on the elevator.
	player_star.visible = true
	
	var elevator_tween := create_tween()
	elevator_tween.set_parallel(true)
	elevator_tween.set_trans(Tween.TRANS_CUBIC)
	elevator_tween.set_ease(Tween.EASE_OUT)
	
	elevator_tween.tween_property(elevator_visual, "global_position", elevator_landing.global_position, 0.45)
	
	elevator_tween.tween_property(player_star, "global_position", elevator_landing.global_position + elevator_player_offset, 0.45)
	
	await elevator_tween.finished
	
	# The player exits the elevator.
	player_star.curr_apex = elevator_room.room_apex
	await player_star.move(elevator_exit.global_position)
	
	# Reveal the boss icon.
	elevator_room.icon_holder.visible = true
	elevator_room.icon_holder.modulate.a = 0.0
	
	elevator_room.sprout_tentacles(28.0, 1.0)
	
	var icon_tween := create_tween()
	icon_tween.tween_property(elevator_room.icon_holder, "modulate:a", 1.0, 0.25)

# Map visual tranision code
func tween_map(direction: String):
	var target_pos: Vector2
	var target_zoom: Vector2
	var target_alpha: float
	
	match direction:
		"In":
			target_pos = player_star.global_position
			target_zoom = Vector2(3.0, 3.0)
			target_alpha = 0.0
		"Out":
			target_pos = Vector2.ZERO
			target_zoom = Vector2.ONE
			target_alpha = 1.0
		"Snatch":
			target_pos = player_star.global_position
			target_zoom = Vector2(1.5, 1.5)
			target_alpha = 1.0
	
	var tween: Tween = create_tween()
	
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(scene_cam, "global_position", target_pos, 0.5)
	tween.tween_property(scene_cam, "zoom", target_zoom, 0.5)
	tween.tween_property(curr_layout, "modulate:a", target_alpha, 0.5)
	tween.tween_property(curr_background.bg_elements, "modulate:a", target_alpha, 0.5)
	
	return tween.finished

# ===== Link Room helpers =====

# If Room is linked, set proper map state, INFECT partner room and enter room
func _on_link_confirmed() -> void:
	if pending_room == null:
		return
	
	var selected_room: MapRoom = pending_room
	var linked_rooms: Array[MapRoom] = pending_link_rooms.duplicate()
	
	# Save this before infection removes any inner-room properties.
	var selected_is_inner: bool = curr_room != null \
		and curr_room.get_property(InnerRoomProperty)
	
	var selected_main_room: MapRoom = curr_room \
		if selected_is_inner else null
	
	clear_link_prompt()
	
	# Linked rooms are infected immediately.
	for linked_room: MapRoom in linked_rooms:
		instant_infect(linked_room)

	await enter_room(
		selected_room,
		selected_is_inner,
		selected_main_room
	)

# If Room is linked and confirmation is cnacled, undo control lock and do nothing
func _on_link_canceled() -> void:
	if pending_room == null:
		return

	clear_link_prompt()
	control_lock = false

# Check if room with link Property's partner is pointing to it too
func has_link_to(room: MapRoom, target_room: MapRoom) -> bool:
	for property: RoomProperty in room.room_properties:
		var link_property = property as LinkedProperty
		
		if link_property != null and link_property.linked_room == target_room:
			return true
		
	return false

# Remove confrimation box and associated check variables
func clear_link_prompt() -> void:
	pending_room = null
	pending_link_rooms.clear()

# ===== Misc Helpers =====

# Set random Room Type from layout weights
func get_room() -> RType:
	var weighted_sum: int = 0
	
	for n in layout_weights:
		weighted_sum += layout_weights[n]
	
	var type: int = rng.randi_range(0, weighted_sum - 1)
	
	for n in layout_weights:
		if type < layout_weights[n]:
			return n
		type -= layout_weights[n]
	
	return RType.NONE

# Returns an array containing all inner and main rooms
func get_all_rooms() -> Array[Node]:
	return room_bank + inner_room_bank

# Provide partner rooms the passed room is linked too, removing links if partner is INFECTED
func get_linked_rooms(room: MapRoom) -> Array[MapRoom]:
	var linked_rooms: Array[MapRoom] = []
	
	for property: RoomProperty in room.room_properties:
		var link_property = property as LinkedProperty
		
		if link_property == null or link_property.linked_room == null:
			continue
		
		var linked_room: MapRoom = link_property.linked_room
		if linked_room.room_type == RType.INFECTED:
			room.remove_property(LinkedProperty)
			linked_room.remove_property(LinkedProperty)
			continue
		
		# Require the other room to link back.
		if has_link_to(link_property.linked_room, room):
			if not linked_rooms.has(link_property.linked_room):
				linked_rooms.append(link_property.linked_room)
	
	return linked_rooms

func check_elevator_unlock() -> void:
	if elevator_room == null:
		return
	
	for node in get_all_rooms():
		var room := node as MapRoom
	
		if room == null or room == elevator_room:
			continue
		
		if not room.visible:
			continue
		
		if room.room_type != RType.EXPLORED \
		and room.room_type != RType.INFECTED:
			elevator_room.click_lock = true
			return
	
	# Every normal and inner room is finished.
	elevator_room.click_lock = false
	elevator_room.sprout_tentacles(28.0, 0.3)

# Random Config Setter for combat dialog on scene change to combat scene
func get_random_config(type: RType) -> CombatDialogueConfig:
	var config = CombatDialogueConfig.new()
	
	match (type):
		RType.TUTORIAL:
			config = load("res://Text Box Stuff/StoryRoomConfigs/TutorialConfig.tres")
		RType.COMBAT:
			GlobalRunManager.select_standard_monster()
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
		RType.E_COMBAT:
			GlobalRunManager.select_elite_monster()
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

func _spawn_charm_reward_screen(options_count: int) -> void:
	var card_holder = current_harness_int.get_node_or_null("Main_v2/Player Objects/CharmHolder")
	var screen_scene = preload("res://Keychains/Scenes/charm_selection_screen.tscn")
	var screen_instance = screen_scene.instantiate()
	
	add_child(screen_instance)
	screen_instance.setup_rewards(options_count)
