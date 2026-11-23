extends Node2D
class_name MapMaster

enum RType {NONE, COMBAT, E_COMBAT, EVENT, BOSS, INFECTED, EXPLORED}

const ICONS: Dictionary[RType, Resource] = {
	RType.COMBAT: preload("res://Map Stuff/Sprites/Icons/combat_icon.svg"),
	RType.E_COMBAT: preload("res://Map Stuff/Sprites/Icons/elite_icon.svg"),
	RType.EVENT: preload("res://Map Stuff/Sprites/Icons/event_icon.svg"),
	RType.BOSS: preload("res://Map Stuff/Sprites/Icons/boss_icon.svg"),
	RType.INFECTED: preload("res://Map Stuff/Sprites/Icons/infected_icon.svg"),
	RType.EXPLORED: preload("res://Map Stuff/Sprites/Icons/explored_icon.svg"),
}

# Paths to floor layout scenes {FloorID, Path}
const LAYOUTS: Dictionary[int, String] = {
	1 : "res://Map Stuff/Scenes/layout_1.tscn", 
}

const BACKGROUNDS: Dictionary[int, String] = {
	1: "res://Map Stuff/Scenes/Backgrounds/map_background_1.tscn"
}

const INFECTABLE: Array[RType] = [RType.COMBAT, RType.EVENT, RType.E_COMBAT]

@onready var player_star: PlayerStar = $PlayerStar
@onready var scene_cam: Camera2D = $Camera2D

# Weights for how common a RType is chosen, weights adding too 100 are represented as percents
var layout_weights: Dictionary[RType, int] = {
	RType.COMBAT : 50,
	RType.EVENT : 30,
	RType.E_COMBAT : 20,
}

# Debug Harness
var test_harness : PackedScene = preload("res://test_first_scene.tscn")

var room_bank: Array[Node] = []
var curr_room: MapRoom
var curr_layout: Node2D
var curr_background: Background

var rng := RandomNumberGenerator.new()
var camera_pos: Vector2 = Vector2.ZERO
var camera_zoom: Vector2 = Vector2.ONE
var control_lock: bool = true

# For Debug purposes, randomly loads a possible layout off opening the scene
func _ready() -> void:
	var init_layout: int = randi_range(1, LAYOUTS.size())
	var init_bg: int = randi_range(1, BACKGROUNDS.size())
	var bg: Background = load(BACKGROUNDS[init_bg]).instantiate()
	
	
	player_star.visible = false
	camera_pos = scene_cam.global_position
	
	add_child(bg)
	curr_background = bg
	
	spawnLayout(init_layout)
	
	

# Spawns new floor layout from "layout_dict" from FloorID
func spawnLayout(room_id: int) -> void:
	var layout_scene: PackedScene = load(LAYOUTS[room_id])
	var scene := layout_scene.instantiate()
	
	add_child(scene)
	curr_layout = scene
	
	room_bank = scene.get_node("Rooms").get_children()
	var init_apex: ApexNode = scene.get_node("ApexNodes/Apex1")
	
	player_star.global_position = init_apex.global_position
	player_star.curr_apex = init_apex
	player_star.apex_bank = scene.get_node("ApexNodes").get_children()
	player_star.visible = true
	
	# Randomly asign room types to existing rooms, scales to added types automatically
	for child in room_bank:
		if child.room_type == RType.NONE:
			child.room_type = get_room()
			
		update_room_visuals(child)
		child.roomClicked.connect(_on_room_clicked)
		child.type_changed.connect(update_room_visuals)
		
	infect_room()
	control_lock = false

# Updates icon texture for a specified room based on assigned RType
func update_room_visuals(room: MapRoom) -> void:
	room.icon_holder.texture = ICONS.get(room.room_type)
	
	if room.room_type == RType.EXPLORED:
		room.fade_lock = true
	
	if room.room_type == RType.INFECTED:
		room.sprout_tentacles()
		room.fade_lock = true
	else:
		room.retract_tentacles()
	
# Helper function to assign RTypes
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

# Reciving Function for layout rooms being clicked; Adjust function as needed (Scene shifts, etc.)
func _on_room_clicked(room: MapRoom, room_type: RType) -> void:
	if control_lock:
		return
	
	curr_room = room
	control_lock = true
	
	#var inst = test_harness.instantiate()
	#inst.dialogue_config = get_random_config(room_type)
	#inst.controller_script = EncounterController.new()
	#inst.encounter_finished.connect(_on_encounter_resolved)
	
	# Move player outside the room, then inside the room
	await player_star.move_star(room, "Outer")
	await room.open_door()
	await player_star.move_star(room, "Inner")
	
	player_star.visible = false
	
	# Tween to animate Map closing / shrinking down
	await tween_map("In")
	
	camera_pos = scene_cam.global_position
	camera_zoom = scene_cam.zoom
	
	#add_child(inst)
	
	#scene_cam.position = Vector2(960, 480)
	#scene_cam.zoom = Vector2.ONE
	
	await get_tree().create_timer(1.0).timeout
	
	_on_encounter_resolved()

func get_random_config(type: RType) -> CombatDialogueConfig:
	var config = CombatDialogueConfig.new()
	
	match (type):
		RType.COMBAT:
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
			config.enemy_hurt_dialogue = "res://Text Box Stuff/Dialogue Files/enemy_elite_hurt_variation1.json"
			config.enemy_dead_dialogue = "res://Text Box Stuff/Dialogue Files/enemy_elite_defeat_variation1.json"
			config.low_sanity_dialogue = "res://Text Box Stuff/Dialogue Files/player_low_sanity_variation1.json"
			config.player_dead_dialogue = "res://Text Box Stuff/Dialogue Files/player_defeat_variation2.json"
			config.enemy_first_time_dialogue = "res://Text Box Stuff/Dialogue Files/enemy_elite_intro_variation1.json"
			config.critical_sanity_dialogue = "res://Text Box Stuff/Dialogue Files/player_critical_sanity_variation1.json"
		RType.EVENT:
			config.instant_event_dialogue = "res://Text Box Stuff/Dialogue Files/test1.json"
		RType.BOSS:
			pass
	return config

func _on_encounter_resolved() -> void:
	scene_cam.position = camera_pos
	scene_cam.zoom = camera_zoom
	
	
	
	await tween_map("Out")
	pass_turn()
	# Move player star back out of the current room
	player_star.visible = true
	
	await player_star.move_star(curr_room, "Outer")
	await curr_room.close_door()
	
	curr_room = null
	control_lock = false

func pass_turn() -> void:
	if curr_room:
		curr_room.room_type = RType.EXPLORED
	
	for room in room_bank:
		for prop in room.room_properties:
			prop.on_pass_turn(room)
	
	infect_room()
	infect_room()

func infect_room() -> void:
	var candidates: Array[Node] = []
	for room in room_bank:
		if room.room_type in INFECTABLE and not room.get_property(InfectionProperty):
			candidates.append(room)
	
	if not candidates.is_empty():
		candidates.pick_random().add_property(InfectionProperty.new())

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
	
	var tween: Tween = create_tween()
	
	tween.set_parallel(true)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(scene_cam, "global_position", target_pos, 0.5)
	tween.tween_property(scene_cam, "zoom", target_zoom, 0.5)
	tween.tween_property(curr_layout, "modulate:a", target_alpha, 0.5)
	
	return tween.finished
