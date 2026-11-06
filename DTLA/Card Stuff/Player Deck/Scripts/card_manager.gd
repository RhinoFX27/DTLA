extends Node2D

const COLLISION_MASK_CARD = 1
const COLLISION_MASK_CARD_SLOT = 2
const COLLISION_MASK_PLAY_AREA = 16
const COLLISION_MASK_LINE_INDICATOR = 32
const DEFAULT_CARD_MOVE_SPEED = 0.1

var card_being_dragged
var screen_size
var is_hovering_on_card
var player_hand_reference
var main_scene_reference

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	player_hand_reference = $"../Player Objects/PlayerHand"
	main_scene_reference = $".."
	$"../InputManager".connect("left_mouse_button_released", on_left_click_released)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if card_being_dragged:
		var mouse_pos = get_global_mouse_position()
		card_being_dragged.position = Vector2(clamp(mouse_pos.x, 0, screen_size.x), clamp(mouse_pos.y, 0, screen_size.y))

# Starts dragging the card.
func start_drag(card):
	card.scale = Vector2(0.5, 0.5)
	card_being_dragged = card

# Finish dragging the card.
func finish_drag():
	# Resize the card.
	card_being_dragged.scale = Vector2(0.55, 0.55)
	
	# Ability activation for non-targeting cards.
	if card_being_dragged.targets == 0:
		var in_play_area = raycast_check_for_play_area()
		if in_play_area:
			player_hand_reference.remove_card_from_hand(card_being_dragged)
			card_being_dragged.ability_script.trigger_ability(main_scene_reference)
			#player_hand_reference.remove_card_from_hand(card_being_dragged)
			$"..".update_score()
		else:
			player_hand_reference.add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVE_SPEED)
	
	# Ability activation for card targeting cards.
	elif card_being_dragged.targets == 1:
		var card_slot_found = raycast_check_for_card_slot()
		if card_slot_found and card_slot_found.card_in_slot:
			card_being_dragged.ability_script.trigger_ability(card_slot_found)
			player_hand_reference.remove_card_from_hand(card_being_dragged)
			$"..".update_score()
		else:
			player_hand_reference.add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVE_SPEED)
	
	# Ability activation for line targeting cards.
	elif card_being_dragged.targets == 2:
		var target_line = raycast_check_for_line_indicator()
		if target_line:
			if target_line.line_info[0].card_in_slot or target_line.line_info[1].card_in_slot or target_line.line_info[2].card_in_slot:
				card_being_dragged.ability_script.trigger_ability(target_line.line_info, main_scene_reference)
				player_hand_reference.remove_card_from_hand(card_being_dragged)
				$"..".update_score()
			else:
				player_hand_reference.add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVE_SPEED)
		else:
			player_hand_reference.add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVE_SPEED)
	
	card_being_dragged = null

# Connects signals for hovering over cards.
func connect_card_signals(card):
	card.connect("hovered", on_hovered_over_card)
	card.connect("hovered_off", on_hovered_off_card)

# Finishes draging a card.
func on_left_click_released():
	if card_being_dragged:
		finish_drag()

# Starts the hover state for cards.
func on_hovered_over_card(card):
	if !is_hovering_on_card:
		is_hovering_on_card = true
		highlight_card(card, true) # Double check this

# Ends the hover state for cards.
func on_hovered_off_card(card):
	highlight_card(card, false)
	# Check if hovered off card straight on to another card
	var new_card_hovered = raycast_check_for_card()
	if new_card_hovered:
		highlight_card(new_card_hovered, true)
	else:
		is_hovering_on_card = false

# Scales the card for the highlighting.
func highlight_card(card, hovered):
	if hovered:
		card.scale = Vector2(0.55, 0.55)
		card.z_index = 2
	else:
		card.scale = Vector2(0.5, 0.5)
		card.z_index = 1

# Checks to see if card is clicked on.
func raycast_check_for_card():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return get_card_with_highest_z_index(result)
	return null

# Checks to see if card slot is under cursor.
func raycast_check_for_card_slot():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD_SLOT
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return result[0].collider.get_parent()
	return null

# Checks to see if play area is under cursor.
func raycast_check_for_play_area():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_PLAY_AREA
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return result[0].collider.get_parent()
	return null

# Checks to see if line indicator is under cursor.
func raycast_check_for_line_indicator():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_LINE_INDICATOR
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return result[0].collider.get_parent()
	return null

# Finds Highest Z Card
func get_card_with_highest_z_index(cards):
	# Assume the first card has the highest z index
	var highest_z_card = cards[0].collider.get_parent()
	var highest_z_index = highest_z_card.z_index
	
	# Loop through the rest if the cards checking for a higher z index
	for i in range(1, cards.size()):
		var current_card = cards[i].collider.get_parent()
		if current_card.z_index > highest_z_index:
			highest_z_card = current_card
			highest_z_index = current_card.z_index
	return highest_z_card
