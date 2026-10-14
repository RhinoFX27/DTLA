class_name CardGrid
extends Node2D

enum Style {
	Basic3x3,
	Donut
}

const GRID_PLACE = preload("res://Card Stuff/CPU Deck/Scenes/grid_place.tscn")

@export var grid_spacing_x = 40
@export var grid_spacing_y = 60
@export var top_left_grid_start : Vector2
@export var style: Style = Style.Basic3x3
@export var score_per_blackjack_type : Dictionary[DeckCard.Suit, int]= {
	DeckCard.Suit.HEARTS: 10,
	DeckCard.Suit.DIAMONDS: 100,
	DeckCard.Suit.SPADES: 1000,
	DeckCard.Suit.CLUBS: 10000,
	DeckCard.Suit.MIXED: 1
}

var gridArray : Array[GridPlace] = []
var gridConnectionList : Array[Array] = []
var boardSums : Array[int] = []
var boardConnectionSuits : Array[DeckCard.Suit] = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$TopLeftGridSpot.global_position = top_left_grid_start
	generateGrid()
	set_label_pos()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func set_label_pos():
	$Labels/Label1.global_position = $TopLeftGridSpot.global_position + Vector2(grid_spacing_x * 2.7, 0)
	$Labels/Label2.global_position = $Labels/Label1.global_position + Vector2(0, grid_spacing_y)
	$Labels/Label3.global_position = $Labels/Label2.global_position + Vector2(0, grid_spacing_y)
	$Labels/Label4.global_position = $TopLeftGridSpot.global_position + Vector2(0, grid_spacing_y * 2.7)
	$Labels/Label5.global_position = $Labels/Label4.global_position + Vector2(grid_spacing_x, 0)
	$Labels/Label6.global_position = $Labels/Label5.global_position + Vector2(grid_spacing_x, 0)
	
	$ConnectionSymbols/Symbol1.global_position = $Labels/Label1.global_position + Vector2(40, 0)
	$ConnectionSymbols/Symbol2.global_position = $Labels/Label2.global_position + Vector2(40, 0)
	$ConnectionSymbols/Symbol3.global_position = $Labels/Label3.global_position + Vector2(40, 0)
	$ConnectionSymbols/Symbol4.global_position = $Labels/Label4.global_position + Vector2(0, 40)
	$ConnectionSymbols/Symbol5.global_position = $Labels/Label5.global_position + Vector2(0, 40)
	$ConnectionSymbols/Symbol6.global_position = $Labels/Label6.global_position + Vector2(0, 40)

func play_col(col: int, card : DeckCard) -> GridPlace:
	return make_play(col-1, card, "slide_down")

func play_row(row: int, card: DeckCard):
	return make_play((row-1)*3, card, "slide_right")


func make_play(grid_index: int, card: DeckCard, movement: String) -> GridPlace:
	var grid_place = gridArray[grid_index]
	grid_place.call(movement, card)
	calculate_board()
	
	return grid_place

func score_board() -> int:
	var score = 0
	var scores = scoreBlackJacks()
	for key in scores.keys():
		score += score_per_blackjack_type[key] * scores[key]
	print(score)
	
	return score

func clear_grid():
	for grid in gridArray:
		grid.clear()
	calculate_board()

func increase_card(index: int = 0, amount: int = 1):
	index = clamp(index, 0, len(gridArray) - 1)
	if gridArray[index].card:
		gridArray[index].card.increase_value(amount)
	calculate_board()

func decrease_card(index: int = 0, amount: int = 1):
	index = clamp(index, 0, len(gridArray) - 1)
	if gridArray[index].card:
		gridArray[index].card.decrease_value(amount)
	calculate_board()

func change_card_value(index: int = 0, value: int = 1):
	index = clamp(index, 0, len(gridArray) - 1)
	if gridArray[index].card:
		gridArray[index].card.value = value
	calculate_board()

func change_card_suit(index: int = 1, to_suit: DeckCard.Suit = DeckCard.Suit.HEARTS):
	index = clamp(index, 0, len(gridArray) - 1)
	if gridArray[index].card:
		gridArray[index].card.suit = to_suit
	calculate_board()

## The effect should be the function name that you want to call on all[br]
## matching cards such as "decrease_card"[br]
## the condition should be a string name of one of the suits, "hearts" or "spades"[br]
## or the value of the card, "1", "5", "8", "aces", "queens"
## the args parameter should be an array of the arguments that would have been passed into the
## function that would be called on each card[br][br]
## Usage: apply_effect_to_all_cards("change_card_suit_at_index", "diamonds", [DeckCard.Suit.SPADES])[br]
## Changes all diamond cards on the board to spades.
func apply_effect_to_all_cards(effect: String = "", condition: String = "", args : Array = []):
	var formatted_condition = condition.to_lower()
	var formatted_value = formatted_condition.to_int()
	if effect == "":
		return
	if condition == "":
		for i in range(len(gridArray)): 
			if gridArray[i].card == null:
				continue
			callv(effect, [i] + args)
	if formatted_condition == "hearts":
		for i in range(len(gridArray)):
			if gridArray[i].card == null:
				continue
			if gridArray[i].card.suit == DeckCard.Suit.HEARTS:
				callv(effect, [i] + args)
	elif formatted_condition == "diamonds":
		for i in range(len(gridArray)):
			if gridArray[i].card == null:
				continue
			if gridArray[i].card.suit == DeckCard.Suit.DIAMONDS:
				callv(effect, [i] + args)
	elif formatted_condition == "spades":
		for i in range(len(gridArray)):
			if gridArray[i].card == null:
				continue
			if gridArray[i].card.suit == DeckCard.Suit.SPADES:
				callv(effect, [i] + args)
	elif formatted_condition == "clubs":
		for i in range(len(gridArray)):
			if gridArray[i].card == null:
				continue
			if gridArray[i].card.suit == DeckCard.Suit.CLUBS:
				callv(effect, [i] + args)
	elif formatted_condition == "aces":
		for i in range(len(gridArray)):
			if gridArray[i].card == null:
				continue
			if gridArray[i].card.value == 1:
				callv(effect, [i] + args)
	elif formatted_condition == "jacks":
		for i in range(len(gridArray)):
			if gridArray[i].card == null:
				continue
			if gridArray[i].card.value == 11:
				callv(effect, [i] + args)
	elif formatted_condition == "queens":
		for i in range(len(gridArray)):
			if gridArray[i].card == null:
				continue
			if gridArray[i].card.value == 12:
				callv(effect, [i] + args)
	elif formatted_condition == "kings":
		for i in range(len(gridArray)):
			if gridArray[i].card == null:
				continue
			if gridArray[i].card.value == 13:
				callv(effect, [i] + args)
	elif formatted_value >= 1 and formatted_value <= 13:
		for i in range(len(gridArray)):
			if gridArray[i].card == null:
				continue
			if gridArray[i].card.value == formatted_value:
				callv(effect, [i] + args)
	else:
		print("not implemented all effect yet")

## WARNING : Doesn't handle edge case of multiple aces in line (OR DOES IT LOL?)
func calculate_board():
	boardSums = []
	boardConnectionSuits = []
	for connection in gridConnectionList:
		var suit_types : Array[DeckCard.Suit]
		var sum = 0
		var had_ace : bool = false
		for place in connection:
			var grid_place = gridArray[place]
			var card = grid_place.card
			if card:
				if card.value == 1:
					had_ace = true
				sum += min(card.value, 10)
				suit_types.append(card.suit)
				
		if had_ace and sum <= 11:
			sum += 10
		boardSums.append(sum)
		
		var running_suit : DeckCard.Suit = DeckCard.Suit.MIXED
		if len(suit_types):
			running_suit = suit_types[0]
		for suit in suit_types:
			if running_suit != suit:
				running_suit = DeckCard.Suit.MIXED
				break
		boardConnectionSuits.append(running_suit)
	set_labels()

func set_labels():
	for i in range(0, len(gridConnectionList)):
		var label : Label = $Labels.get_child(i)
		label.text = str(boardSums[i])
		if boardSums[i] > 21:
			label.self_modulate = Color.RED
		elif boardSums[i] == 21:
			label.self_modulate = Color.GREEN
		else:
			label.self_modulate = Color.WHITE
	
	for i in range(0, len(boardConnectionSuits)):
		var card = DeckCard.new()
		var connection_symbol : Sprite2D = $ConnectionSymbols.get_child(i)
		card.suit = boardConnectionSuits[i]

		connection_symbol.show()
		match card.suit:
			DeckCard.Suit.MIXED:
				connection_symbol.hide()
				connection_symbol.self_modulate = Color.WHITE
			DeckCard.Suit.HEARTS:
				connection_symbol.self_modulate = Color(0.964, 0.319, 0.467, 1.0)
			DeckCard.Suit.DIAMONDS:
				connection_symbol.self_modulate = Color(1.0, 0.0, 0.0, 1.0)
			DeckCard.Suit.CLUBS:
				connection_symbol.self_modulate = Color(0.0, 0.0, 0.58, 1.0)
			DeckCard.Suit.SPADES:
				connection_symbol.self_modulate = Color(0.178, 0.001, 0.317, 1.0)
			_:
				connection_symbol.self_modulate = Color(0.0, 0.671, 0.422, 1.0)


## Returns an list, where each element is a list of cards in a blackJack line
func get_BlackJack_lines() -> Array[Array]:
	var lines : Array[Array] = []
	
	var scored_indices = []
	for i in range(len(boardSums)):
		if boardSums[i] == 21:
			scored_indices.append(i)
	
	for index in scored_indices:
		var line_cards : Array[DeckCard] = []
		for grid_index in gridConnectionList[index]:
			if gridArray[grid_index].card:
				line_cards.append(gridArray[grid_index].card)
		
		lines.append(line_cards)
	return lines


## Actually clears the board of blackjack cards and recalculates the lines[br]
## Call get_BlackJack_lines() before this function to get the info of the blackjacks[br]
## This retruns a dict that matches each suit type to how many unique BlackJacks were scored
func scoreBlackJacks() -> Dictionary[DeckCard.Suit, int]:
	var scoring_dict : Dictionary[DeckCard.Suit, int] = {
		DeckCard.Suit.HEARTS: 0,
		DeckCard.Suit.DIAMONDS: 0,
		DeckCard.Suit.SPADES: 0,
		DeckCard.Suit.CLUBS: 0,
		DeckCard.Suit.MIXED: 0
	}
	var scored_indices = []
	for i in range(len(boardSums)):
		if boardSums[i] == 21:
			scored_indices.append(i)
	
	for index in scored_indices:
		var scoring_suit: DeckCard.Suit = boardConnectionSuits[index]
		scoring_dict[scoring_suit] += 1
		if scoring_suit == DeckCard.Suit.MIXED:
			print("Regular scoring blackjack")
		else:
			print("Special Blackjack! Type: ", DeckCard.new(scoring_suit).card_suit_to_name())
		for grid_index in gridConnectionList[index]:
			gridArray[grid_index].clear()
	
	print(scoring_dict)
	calculate_board()
	return scoring_dict

func generateGrid():
	gridArray = []
	gridConnectionList = []
	match style:
		Style.Basic3x3:
			generateGrid3x3()
		_:
			print("generating this type of grid is not implemented yet")

func generateGrid3x3():
	for i in range(0, 9):
		gridArray.append(GRID_PLACE.instantiate())
	
	for i in range(0, 3):
		for j in range (0, 3):
			var individual_position = Vector2(j * grid_spacing_x, i * grid_spacing_y)
			gridArray[i * 3 + j].position = $TopLeftGridSpot.position + individual_position
	
	gridArray[0].connection_right = gridArray[1]
	gridArray[1].connection_right = gridArray[2]
	gridArray[3].connection_right = gridArray[4]
	gridArray[4].connection_right = gridArray[5]
	gridArray[6].connection_right = gridArray[7]
	gridArray[7].connection_right = gridArray[8]
	
	gridArray[0].connection_down = gridArray[3]
	gridArray[1].connection_down = gridArray[4]
	gridArray[2].connection_down = gridArray[5]
	gridArray[3].connection_down = gridArray[6]
	gridArray[4].connection_down = gridArray[7]
	gridArray[5].connection_down = gridArray[8]
	
	gridConnectionList = [
		[0,1,2],
		[3,4,5],
		[6,7,8],
		[0,3,6],
		[1,4,7],
		[2,5,8]
	]
	
	for grid in gridArray:
		add_child(grid)
