extends Node2D

var score : int = 0
var target_index : int = 0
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
		var card : DeckCard = $BlackjackDeck.draw_top_card()
		var sprite = create_debug_card_sprite(card)
		clear_draw_card()
		$DrawCardStart.add_child(sprite)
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
		$BlackjackDeck.discard_top_card()
		clear_draw_card()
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


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func update_score_label():
	$ScoreLabel.text = "Score: " + str(score)

func update_target_index_label():
	$IndexTargetLabel.text = "Target Index: " + str(target_index)

func clear_draw_card():
	if $DrawCardStart.get_child_count() >= 1:
			$DrawCardStart.get_child(0).queue_free()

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
	
	var label_value = Label.new()
	label_value.text = str(card.card_value_to_name())
	var label_suit = Label.new()
	label_suit.text = str(card.card_suit_to_name())
	sprite.add_child(label_value)
	sprite.add_child(label_suit)
	label_value.position = sprite.position - Vector2(50, 50)
	label_suit.position = sprite.position - Vector2(50, 30)
	label_value.modulate = Color.WHITE
	label_suit.modulate = Color.WHITE
	return sprite

func play_card_grid(index: int, movement: String):
	var card = $BlackjackDeck.play_top_card()
	var card_sprite : Sprite2D  = create_debug_card_sprite(card)
	clear_draw_card()
	
	var first_grid = $CardGrid.call(movement, index, card)
	first_grid.card_sprite = card_sprite
	first_grid.add_child(card_sprite)
	
	card_sprite.global_position = $DrawCardStart.global_position
	var tween := create_tween()
	tween.tween_property(card_sprite, "global_position", first_grid.global_position, 1.0)



func _on_down_1_pressed() -> void:
	play_card_grid(1, "play_col")

func _on_down_2_pressed() -> void:
	play_card_grid(2, "play_col")

func _on_down_3_pressed() -> void:
	play_card_grid(3, "play_col")

func _on_right_1_pressed() -> void:
	play_card_grid(1, "play_row")

func _on_right_2_pressed() -> void:
	play_card_grid(2, "play_row")

func _on_right_3_pressed() -> void:
	play_card_grid(3, "play_row")
