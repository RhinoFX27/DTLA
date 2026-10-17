extends Node2D

var score : int = 0
var target_index : int = 0
var mouse_over_card_id = 0
var mouse_over_card : DeckCard = null
var mouse_over_texture : TextureRect = null
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	$ClearPlayAreaButton.pressed.connect(func():
		$CardGrid.clear_grid()
		score = 0
		update_score_label()
	)
	
	$ScoreBlackJackButton.pressed.connect(func():
		score += $CardGrid.score_board()
		update_score_label()
	)
	
	$DrawButton.pressed.connect(func():
		var cards : Array[DeckCard] = $BlackjackDeck.draw_cards()
		for card in cards:
			var sprite = create_debug_card_sprite(card)
			sprite.name = "Card_Sprite_" + str(card.id)
			sprite.position += Vector2(0, $DrawCardStart.get_child_count() * 150)
			$DrawCardStart.add_child(sprite)
			sprite.z_index = -$DrawCardStart.get_child_count()
	)
	
	$ArbitraryIdButton.pressed.connect(func():
		var card : DeckCard = $BlackjackDeck.play_card_id(mouse_over_card_id)
		if card:
			clear_draw_card(card.id)
			play_card_grid(3, "play_col", card)
		else:
			print("no card moused over")
	)
	
	$IndexChangeButton.pressed.connect(func():
		target_index = (target_index + 1) % 9
		update_target_index_label()
	)
	
	
	$IncreaseButton.pressed.connect(func():
		$CardGrid.increase_card(target_index, 1)
		update_card_sprite_at_target_index()
	)
	
	$DecreaseButton.pressed.connect(func():
		$CardGrid.decrease_card(target_index, 1)
		update_card_sprite_at_target_index()
	)
	
	$DiscardButton.pressed.connect(func():
		var card = $BlackjackDeck.discard_top_card()
		clear_draw_card(card.id)
	)
	
	$ReshuffleButton.pressed.connect(func():
		$BlackjackDeck.reshuffle_discard_pile()
	)
	
	$Change_all_hearts_to_spades_button.pressed.connect(func():
		$CardGrid.apply_effect_to_all_cards("change_card_suit", "hearts", [DeckCard.Suit.SPADES])
		update_all_card_sprites()
	)
	
	$Change_all_spades_to_diamonds_button.pressed.connect(func():
		$CardGrid.apply_effect_to_all_cards("change_card_suit", "spades", [DeckCard.Suit.DIAMONDS])
		update_all_card_sprites()
	)
	
	$Change_all_diamonds_to_clubs_button.pressed.connect(func():
		$CardGrid.apply_effect_to_all_cards("change_card_suit", "diamonds", [DeckCard.Suit.CLUBS])
		update_all_card_sprites()
	)
	
	$Change_all_clubs_to_hearts_button.pressed.connect(func():
		$CardGrid.apply_effect_to_all_cards("change_card_suit", "clubs", [DeckCard.Suit.HEARTS])
		update_all_card_sprites()
	)
	
	$Increment_hearts_button.pressed.connect(func():
		$CardGrid.apply_effect_to_all_cards("increase_card", "hearts", [3])
		update_all_card_sprites()
	)
	
	$Decrement_spades_button.pressed.connect(func():
		$CardGrid.apply_effect_to_all_cards("decrease_card", "spades", [2])
		update_all_card_sprites()
	)
	
	$fours_to_diamonds_button.pressed.connect(func():
		$CardGrid.apply_effect_to_all_cards("change_card_suit", "4", [DeckCard.Suit.DIAMONDS])
		update_all_card_sprites()
	)
	
	$eights_to_aces_button.pressed.connect(func():
		$CardGrid.apply_effect_to_all_cards("change_card_value", "8", [1])
		update_all_card_sprites()
	)
	
	$Increase_non_hearts_button.pressed.connect(func():
		$CardGrid.apply_effect_to_all_cards("increase_card", "", [1])
		$CardGrid.apply_effect_to_all_cards("decrease_card", "hearts", [1])
		update_all_card_sprites()
	)
	
	$DiscardDrawnButton.pressed.connect(func():
		var discarded = $BlackjackDeck.discard_all_drawn()
		for d : DeckCard in discarded:
			print(d.get_card_name(), " ", d.id)
		clear_all_drawn_card()
	)
	
	$BottomDeckButton.pressed.connect(func():
		$BlackjackDeck.bottom_deck_all_drawn()
		$BlackjackDeck.print_all_cards()
		clear_all_drawn_card()
	)

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			pass

func update_score_label():
	$ScoreLabel.text = "Score: " + str(score)

func update_target_index_label():
	$IndexTargetLabel.text = "Target Index: " + str(target_index)

func clear_draw_card(id: int):
	var removal = null
	for child in $DrawCardStart.get_children():
		if child.name == "Card_Sprite_" + str(id):
			child.queue_free()
			removal = child
			break
	if removal:
		$DrawCardStart.remove_child(removal)
	update_drawn_card_sprite()

func update_drawn_card_sprite():
	if $DrawCardStart.get_child_count() == 0 and $BlackjackDeck.top_card != null:
		var sprite = create_debug_card_sprite($BlackjackDeck.top_card)
		sprite.name = "Card_Sprite_" + str($BlackjackDeck.top_card.id)
		#sprite.position -= Vector2($DrawCardStart.get_child_count() * 5, 0)
		sprite.position += Vector2(0, $DrawCardStart.get_child_count() * 150)
		$DrawCardStart.add_child(sprite)
		sprite.z_index = -$DrawCardStart.get_child_count()
	
	for card_i in range($DrawCardStart.get_child_count()):
		var sprite : Sprite2D = $DrawCardStart.get_child(card_i)
		#sprite.global_position = $DrawCardStart.global_position - Vector2(5 * card_i, 0)
		sprite.global_position = $DrawCardStart.global_position + Vector2(0, 150*card_i)
		sprite.z_index = -card_i

func clear_all_drawn_card():
	for child in $DrawCardStart.get_children():
		child.queue_free()
	for child in $DrawCardStart.get_children():
		$DrawCardStart.remove_child(child)
	update_drawn_card_sprite()

func update_all_card_sprites():
	for i in range(9):
		var grid_place = $CardGrid.gridArray[i]
		if grid_place.card:
			update_sprite(grid_place.card_sprite, grid_place.card)

func update_card_sprite_at_target_index():
	var grid_place = $CardGrid.gridArray[target_index]
	if grid_place.card:
		update_sprite(grid_place.card_sprite, grid_place.card)

func update_sprite(sprite: Sprite2D, card: DeckCard):
	match card.suit:
		DeckCard.Suit.HEARTS:
			sprite.self_modulate = Color(0.964, 0.319, 0.467, 1.0)
		DeckCard.Suit.DIAMONDS:
			sprite.self_modulate = Color(1.0, 0.0, 0.0, 1.0)
		DeckCard.Suit.CLUBS:
			sprite.self_modulate = Color(0.0, 0.0, 0.58, 1.0)
		DeckCard.Suit.SPADES:
			sprite.self_modulate = Color(0.178, 0.001, 0.317, 1.0)
		_:
			sprite.self_modulate = Color(0.0, 0.671, 0.422, 1.0)
	var label_value = sprite.get_child(0)
	var label_suit = sprite.get_child(1)
	label_value.text = str(card.card_value_to_name())
	label_suit.text = str(card.card_suit_to_name())
	label_value.position = sprite.position - Vector2(50, 50)
	label_suit.position = sprite.position - Vector2(50, 30)
	label_value.modulate = Color.WHITE
	label_suit.modulate = Color.WHITE

func create_debug_card_sprite(card: DeckCard) -> Sprite2D:
	var sprite = Sprite2D.new()
	sprite.texture = load("res://icon.svg")
	match card.suit:
		DeckCard.Suit.HEARTS:
			sprite.self_modulate = Color(0.964, 0.319, 0.467, 1.0)
		DeckCard.Suit.DIAMONDS:
			sprite.self_modulate = Color(1.0, 0.0, 0.0, 1.0)
		DeckCard.Suit.CLUBS:
			sprite.self_modulate = Color(0.0, 0.0, 0.58, 1.0)
		DeckCard.Suit.SPADES:
			sprite.self_modulate = Color(0.178, 0.001, 0.317, 1.0)
		_:
			sprite.self_modulate = Color(0.0, 0.671, 0.422, 1.0)
	
	var t = create_texture_rect()
	
	var label_value = Label.new()
	label_value.text = str(card.card_value_to_name())
	var label_suit = Label.new()
	label_suit.text = str(card.card_suit_to_name())
	sprite.add_child(label_value)
	sprite.add_child(label_suit)
	sprite.add_child(t)
	label_value.position = sprite.position - Vector2(50, 50)
	label_suit.position = sprite.position - Vector2(50, 30)
	t.global_position = sprite.global_position - Vector2(130, 130)
	t.set_anchors_preset(Control.PRESET_CENTER)
	label_value.modulate = Color.WHITE
	label_suit.modulate = Color.WHITE
	
	sprite.name = "Grid_Card_Sprite_" + str(card.id)
	
	return sprite

func play_card_grid(index: int, movement: String, in_card: DeckCard = null):
	var card = in_card
	if in_card == null:
		card = $BlackjackDeck.play_top_card()
	var card_sprite : Sprite2D  = create_debug_card_sprite(card)
	clear_draw_card(card.id)
	
	var first_grid = $CardGrid.call(movement, index, card)
	first_grid.card_sprite = card_sprite
	first_grid.add_child(card_sprite)
	
	card_sprite.global_position = $DrawCardStart.global_position
	var tween := create_tween()
	tween.tween_property(card_sprite, "global_position", first_grid.global_position, 1.0)


func _on_down_1_pressed() -> void:
	var card : DeckCard = $BlackjackDeck.play_card_id(mouse_over_card_id)
	if card:
		play_card_grid(1, "play_col", card)
	else:
		play_card_grid(1, "play_col")

func _on_down_2_pressed() -> void:
	var card : DeckCard = $BlackjackDeck.play_card_id(mouse_over_card_id)
	if card:
		play_card_grid(2, "play_col", card)
	else:
		play_card_grid(2, "play_col")

func _on_down_3_pressed() -> void:
	var card : DeckCard = $BlackjackDeck.play_card_id(mouse_over_card_id)
	if card:
		play_card_grid(3, "play_col", card)
	else:
		play_card_grid(3, "play_col")

func _on_right_1_pressed() -> void:
	var card : DeckCard = $BlackjackDeck.play_card_id(mouse_over_card_id)
	if card:
		play_card_grid(1, "play_row", card)
	else:
		play_card_grid(1, "play_row")

func _on_right_2_pressed() -> void:
	var card : DeckCard = $BlackjackDeck.play_card_id(mouse_over_card_id)
	if card:
		play_card_grid(2, "play_row", card)
	else:
		play_card_grid(2, "play_row")

func _on_right_3_pressed() -> void:
	var card : DeckCard = $BlackjackDeck.play_card_id(mouse_over_card_id)
	if card:
		play_card_grid(3, "play_row", card)
	else:
		play_card_grid(3, "play_row")


func create_texture_rect() -> TextureRect:
	var t = TextureRect.new()
	t.texture = load("res://icon.svg")
	t.self_modulate = Color(0,0,0, 0.05)
	t.set_anchors_preset(Control.PRESET_CENTER)
	t.mouse_entered.connect(func():
		if t.get_parent().name.substr(0,12) != "Card_Sprite_":
			return
		
		t.self_modulate = Color(1.0, 1.0, 1.0, 0.729)
		mouse_over_card_id = int(t.get_parent().name.substr(12))
		if mouse_over_texture and mouse_over_texture != t:
			mouse_over_texture.self_modulate = Color(0,0,0, 0.05)
		mouse_over_texture = t
		$ArbitraryIdButton.text = "Play card Id " + str(mouse_over_card_id)
		print("moused over ", t.get_parent().name)
	)

	return t
