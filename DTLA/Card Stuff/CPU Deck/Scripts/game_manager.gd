extends Node

signal player_event_tutorial(event_type: String)

const DEFAULT_CARD_MOVE_SPEED = 0.1
const BUST_DAMAGE = 10
const DAMAGE_FOR_BLACKJACK = 10

var deck_database_reference = "res://Card Stuff/Player Deck/Scripts/CardDatabase.gd"
var grid_array = []
var sanity: int:
	get:
		return GlobalRunManager.player_current_sanity
	set(value):
		GlobalRunManager.player_current_sanity = value
var column_one
var column_two
var column_three
var row_one
var row_two
var row_three
var line_array
var is_targeting = false
var cpu_deck_reference
var player_hand_size = 5
var buttons
var indicators
var turns_of_invuln = 0
var player_turn = false
var scored_this_turn := false

@onready var enemy: Enemy = get_tree().get_first_node_in_group("Enemy")

# Various variable asignments.
func _ready() -> void:
	deck_database_reference = preload("res://Card Stuff/card_database.gd")
	player_event_tutorial.connect(GlobalRunManager._on_player_event_tutorial)
	
	grid_array = [$"CPU Objects/CardSlot0", $"CPU Objects/CardSlot1", $"CPU Objects/CardSlot2", $"CPU Objects/CardSlot3", $"CPU Objects/CardSlot4", $"CPU Objects/CardSlot5", $"CPU Objects/CardSlot6", $"CPU Objects/CardSlot7", $"CPU Objects/CardSlot8"]
	$"Text Boxes/Column1Score".text = "0"
	$"Text Boxes/Column2Score".text = "0"
	$"Text Boxes/Column3Score".text = "0"
	$"Text Boxes/Row1Score".text = "0"
	$"Text Boxes/Row2Score".text = "0"
	$"Text Boxes/Row3Score".text = "0"
	$"Text Boxes/SanityCount".text = "Sanity: " + str(sanity)
	
	column_one = [grid_array[0], grid_array[3], grid_array[6]]
	column_two = [grid_array[1], grid_array[4], grid_array[7]]
	column_three = [grid_array[2], grid_array[5], grid_array[8]]
	row_one = [grid_array[0], grid_array[1], grid_array[2]]
	row_two = [grid_array[3], grid_array[4], grid_array[5]]
	row_three = [grid_array[6], grid_array[7], grid_array[8]]
	line_array = [column_one, column_two, column_three, row_one, row_two, row_three]
	
	$"Column Identifiers/Column 1 Indicator".line_info = column_one
	$"Column Identifiers/Column 2 Indicator".line_info = column_two
	$"Column Identifiers/Column 3 Indicator".line_info = column_three
	$"Row Identifiers/Row 1 Indicator".line_info = row_one
	$"Row Identifiers/Row 2 Indicator".line_info = row_two
	$"Row Identifiers/Row 3 Indicator".line_info = row_three
	
	cpu_deck_reference = $"CPU Objects/CPUDeck"
	
	# UI Visual connections
	GlobalRunManager.sanity_changed.connect(update_sanity)
	#GlobalRunManager.sanity_lost.connect($"Text Boxes/SanityLossIndicator".show_damage_popup)
	buttons = [$Buttons/Column1, $Buttons/Column2, $Buttons/Column3, $Buttons/Row1, $Buttons/Row2, $Buttons/Row3, $Buttons/PassTurn]
	
	indicators = [$"Column Identifiers/Column 1 Indicator", $"Column Identifiers/Column 2 Indicator", $"Column Identifiers/Column 3 Indicator", $"Row Identifiers/Row 1 Indicator", $"Row Identifiers/Row 2 Indicator", $"Row Identifiers/Row 3 Indicator"]
	
	await start_timer(1.0)
	_room_entered_charm_check()
	
	start_turn()

# A timer function (Mainly to not have to type out as much).
# Must use await before timer for it to work.
func start_timer(time):
	print("Timer started for: " + str(time))
	await get_tree().create_timer(time).timeout

# Adds card to a slot in the grid.
func add_card_to_slot(card, position, new_card):
	position.card_in_slot = true
	position.card_in_slot_info = card
	animate_card_to_position(card, position.position, DEFAULT_CARD_MOVE_SPEED)
	if new_card:
		card.get_node("AnimationPlayer").play("card_flip")
	update_score()

# Add card to a column.
func add_card_to_column(card, column):
	if column[0].card_in_slot == true:
		move_line_over(column, true)
	column[0].slot_value = card.card_value
	add_card_to_slot(card, column[0], true)
	player_event_tutorial.emit("played_col")
	$SFX/card_flick.play()

# Add card to a row.
func add_card_to_row(card, row):
	if row[0].card_in_slot == true:
		move_line_over(row, true)
	row[0].slot_value = card.card_value
	add_card_to_slot(card, row[0], true)
	player_event_tutorial.emit("played_row")
	$SFX/card_flick.play()

# Increment a line.
func move_line_over(line, card_played):
	if line[2].card_in_slot and (line[1].card_in_slot or not card_played):
		cpu_deck_reference.cpu_discard.append(line[2].card_in_slot_info.raw_card_data)
		cpu_deck_reference.cards_in_grid.erase(line[2].card_in_slot_info)
		var card_value = line[2].card_in_slot_info.card_value
		line[2].card_in_slot_info.queue_free()
		line[2].card_in_slot_info = null
		line[2].card_in_slot = false
		$SFX/card_push.play()
		if card_played:
			deal_damage_to_player(1)
			player_event_tutorial.emit("push_edge")
		if !player_turn:
			deal_damage_to_player(card_value)
	
	if line[1].card_in_slot:
		add_card_to_slot(line[1].card_in_slot_info, line[2], false)
		line[1].card_in_slot_info = null
		line[1].card_in_slot = false
	
	if line[0].card_in_slot:
		add_card_to_slot(line[0].card_in_slot_info, line[1], false)
		line[0].card_in_slot_info = null
		line[0].card_in_slot = false
	update_score()

# Animation handler for cpu cards.
func animate_card_to_position(card, new_position, speed):
	var tween = get_tree().create_tween()
	tween.tween_property(card, "position", new_position, speed)

# Updates the score for lines.
func update_score():
	$"Text Boxes/Column1Score".text = str(calculate_line_score(line_array[0]))
	$"Text Boxes/Column2Score".text = str(calculate_line_score(line_array[1]))
	$"Text Boxes/Column3Score".text = str(calculate_line_score(line_array[2]))
	$"Text Boxes/Row1Score".text = str(calculate_line_score(line_array[3]))
	$"Text Boxes/Row2Score".text = str(calculate_line_score(line_array[4]))
	$"Text Boxes/Row3Score".text = str(calculate_line_score(line_array[5]))
	
	$"Text Boxes/Column1Score".self_modulate = _line_array_to_color_helper(0)
	$"Text Boxes/Column2Score".self_modulate = _line_array_to_color_helper(1)
	$"Text Boxes/Column3Score".self_modulate = _line_array_to_color_helper(2)
	$"Text Boxes/Row1Score".self_modulate = _line_array_to_color_helper(3)
	$"Text Boxes/Row2Score".self_modulate = _line_array_to_color_helper(4)
	$"Text Boxes/Row3Score".self_modulate = _line_array_to_color_helper(5)
	
	update_turn_button()

# Updates the text and color on the pass turn button.
func update_turn_button():
	var possible_blackjacks = 0
	var possible_busts = 0
	
	for i in range(0,6):
		var line_score = calculate_line_score(line_array[i])
		if line_score == 21:
			possible_blackjacks += 1
		if line_score > 21:
			possible_busts += 1
	
	var text = ""
	if possible_blackjacks == 0 and possible_busts == 0:
		text = "No Moves On Board\nYou will miss\nif played..."
	else:
		text = "Play Board to Score\n" + str(possible_blackjacks) + " Blackjacks\n" + str(possible_busts) + " Busts"
	
	$Buttons/PassTurn.text = text
	$Buttons/PassTurn.add_theme_color_override("font_color", Color.WHITE)
	if possible_blackjacks > 0 and possible_busts == 0:
		$Buttons/PassTurn.add_theme_color_override("font_color", Color.GREEN)
	elif possible_busts > 0 and possible_blackjacks == 0:
		$Buttons/PassTurn.add_theme_color_override("font_color", Color.RED)
	elif possible_blackjacks > 0 and possible_busts > 0:
		var denom : float = possible_blackjacks + possible_busts
		var ratio_blackjack : float = possible_blackjacks / denom
		var ratio_busts : float = possible_busts / denom
		$Buttons/PassTurn.add_theme_color_override("font_color", Color(255 * ratio_busts, 255 * ratio_blackjack, 0))

# Draws cards for the player at the start of their turn.
func start_turn():
	player_turn = true
	if turns_of_invuln > 0:
		turns_of_invuln -= 1
	if not GlobalRunManager.tutorial_active or GlobalRunManager.tutorial_can_draw_action_cards():
		for i in range(player_hand_size):
			await start_timer(0.3)
			draw_card()
	await start_timer(1)
	for button in buttons:
		button.disabled = false

# Draws a card for the player.
# This is a pass through for certain functions.
func draw_card():
	$"Player Objects/PlayerDeck".draw_card()
	$SFX/card_flick.play()

func _line_array_to_color_helper(index: int) -> Color:
	var score = calculate_line_score(line_array[index])
	if score < 21:
		return Color.WHITE
	if score > 21:
		return Color.RED
	return Color.GREEN

# Calculates the line score.
func calculate_line_score(line):
	var ace_count = 0
	var score = 0
	for point in line:
		if not point.card_in_slot:
			continue
		if point.card_in_slot_info.card_value == 1:
			score += point.card_in_slot_info.card_value + 10
			ace_count += 1
		else:
			score += point.card_in_slot_info.card_value
			
	while score > 21 and ace_count > 0:
		score -= 10
	return score

# Scores the blackjacks and clears scored lines.
func score_blackjacks():
	var lines_to_clear = []
	var damage_delt = 0
	var blackjacks_scored = []
	scored_this_turn = false
	
	for line in line_array:
		if calculate_line_score(line) == 21:
			lines_to_clear.append(line)
			blackjacks_scored.append(line)
			player_event_tutorial.emit("hit_black_jack")
			scored_this_turn = true
		elif calculate_line_score(line) > 21:
			damage_delt += enemy.get_bust_damage()
			lines_to_clear.append(line)

			player_event_tutorial.emit("hit_bust")

	if damage_delt > 0:
		deal_damage_to_player(damage_delt)
		$SFX/player_takes_damage.play()
		await start_timer(1.0)
	
	if blackjacks_scored.size() != 0:
		$SFX/blackjack_scored.play()
		await start_timer(1.0)
	
	for line in blackjacks_scored:
		deal_damage_to_enemy(DAMAGE_FOR_BLACKJACK, line)
	
	for line in lines_to_clear:
		for point in line:
			if not point.card_in_slot:
				continue
			cpu_deck_reference.cpu_discard.append(point.card_in_slot_info.raw_card_data)
			cpu_deck_reference.cards_in_grid.erase(point.card_in_slot_info.raw_card_data)
			point.card_in_slot = false
			point.card_in_slot_info.queue_free()
			point.card_in_slot_info = null
			point.slot_value = 0
	update_score()

# Deals damage to the player.
func deal_damage_to_player(damage):
	if turns_of_invuln > 0 and !player_turn:
		return
	sanity -= damage

	if GlobalRunManager.tutorial_active:
		if sanity < 1:
			sanity = 1
	player_event_tutorial.emit("player_hurt")

	$SFX/player_takes_damage.play()


# Heals the player.
func heal_player(health_gained):
	sanity += health_gained

# Updates the player health text box.
func update_sanity():
	$"Text Boxes/SanityCount".text = "Sanity: " + str(sanity)

# Deals damage to enemy.
# Takes a line scored for charm reasons.
func deal_damage_to_enemy(damage, line_scored):
	var enemy_recieve_damage = enemy.calculate_base_line_damage(line_scored)
	for charm in $"Player Objects/CharmHolder".charms_instantiated:
		if charm.modifies_damage:
			var modifier_damage = charm.ability_script.trigger_ability(line_scored)
			if modifier_damage != 0:
				charm.flash_activation()
			enemy_recieve_damage += modifier_damage
	enemy.take_damage(enemy_recieve_damage)
	
	if GlobalRunManager.tutorial_active:
		if !GlobalRunManager.ready_for_tutorial_to_conclude():
			if enemy.current_hp < 1:
				enemy.current_hp = 1
	player_event_tutorial.emit("enemy_hurt")



func deal_damage_to_enemy_direct(damage):
	enemy.take_damage(damage)

# Changes the suit of a card to a new suit.
func change_card_suit(card, new_suit):
	card.get_node("CardImage").texture = load(deck_database_reference.CPUCARDS["Sprites"][deck_database_reference.CPUCARDS["Suits"].find(new_suit)])
	card.card_suit = new_suit

# Adds cards to the columns {
func _on_column_1_pressed() -> void:
	add_card_to_column(cpu_deck_reference.draw_card(), [grid_array[0], grid_array[3], grid_array[6]])

func _on_column_2_pressed() -> void:
	add_card_to_column(cpu_deck_reference.draw_card(), [grid_array[1], grid_array[4], grid_array[7]])

func _on_column_3_pressed() -> void:
	add_card_to_column(cpu_deck_reference.draw_card(), [grid_array[2], grid_array[5], grid_array[8]])
# }

# Adds cards to the rows {
func _on_row_1_pressed() -> void:
	add_card_to_row(cpu_deck_reference.draw_card(), [grid_array[0], grid_array[1], grid_array[2]])

func _on_row_2_pressed() -> void:
	add_card_to_row(cpu_deck_reference.draw_card(), [grid_array[3], grid_array[4], grid_array[5]])

func _on_row_3_pressed() -> void:
	add_card_to_row(cpu_deck_reference.draw_card(), [grid_array[6], grid_array[7], grid_array[8]])
# }

# Passes the turn for the player.
func _on_pass_turn_pressed() -> void:
	var cards_on_grid_count = 0
	for slot in grid_array:
		if slot.card_in_slot:
			cards_on_grid_count += 1
	if cards_on_grid_count == 0:
		if $Buttons/PassTurn.text == "Play a\nCard first":
			$Buttons/PassTurn.text = "Press the buttons\nNext to grid"
		else:
			$Buttons/PassTurn.text = "Play a\nCard first"
		return
	
	for button in buttons:
		button.disabled = true
	score_blackjacks()
	player_turn = false
	await start_timer(1.0)
	
	for i in range($"Player Objects/PlayerHand".player_hand.size()):
		await start_timer(0.1)
		$"Player Objects/PlayerHand".remove_card_from_hand($"Player Objects/PlayerHand".player_hand[0])
	await start_timer(1.0)
	
	#Put enemy turn stuff here.
	if !scored_this_turn:
		enemy.take_action()
	
	await start_timer(1.0)
	start_turn()

# All the button functions for the playtest buttons.
func _on_move_row_1_over_pressed() -> void:
	move_line_over(row_one, false)

func _on_move_row_2_over_pressed() -> void:
	move_line_over(row_two, false)

func _on_move_row_3_over_pressed() -> void:
	move_line_over(row_three, false)

func _on_move_column_1_over_pressed() -> void:
	move_line_over(column_one, false)

func _on_move_column_2_over_pressed() -> void:
	move_line_over(column_two, false)

func _on_move_column_3_over_pressed() -> void:
	move_line_over(column_three, false)

func _on_hearts_to_diamonds_pressed() -> void:
	for point in grid_array:
		if point.card_in_slot:
			if point.card_in_slot_info.card_suit == "Heart":
				change_card_suit(point.card_in_slot_info, "Diamond")

func _on_diamonds_to_clubs_pressed() -> void:
	for point in grid_array:
		if point.card_in_slot:
			if point.card_in_slot_info.card_suit == "Diamond":
				change_card_suit(point.card_in_slot_info, "Club")

func _on_clubs_to_spades_pressed() -> void:
	for point in grid_array:
		if point.card_in_slot:
			if point.card_in_slot_info.card_suit == "Club":
				change_card_suit(point.card_in_slot_info, "Spade")

func _on_spades_to_hearts_pressed() -> void:
	for point in grid_array:
		if point.card_in_slot:
			if point.card_in_slot_info.card_suit == "Spade":
				change_card_suit(point.card_in_slot_info, "Heart")

func _room_entered_charm_check():
	var charm_holder = $"Player Objects/CharmHolder"

	if charm_holder:
		for charm in charm_holder.charms_instantiated:
			if charm.ability_script and charm.ability_script.has_method("activate_on_enter_room"):
				if charm.ability_script.activate_on_enter_room(self):
					charm.flash_activation()

func _on_card_manager_line_card_dragged() -> void:
	for indicator in indicators:
		indicator.get_node("HighlightIndicator").visible = true
