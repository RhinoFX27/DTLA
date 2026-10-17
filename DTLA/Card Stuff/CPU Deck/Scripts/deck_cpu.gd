extends Node2D

var cards : Array[DeckCard] = []
var discard_pile : Array[DeckCard] = []
var top_card : DeckCard = null
var drawn_cards : Array[DeckCard] = []
@export var fill_type : FILL_TYPES


enum FILL_TYPES {
	FULL52,
	HEARTS,
	DIAMONDS,
	CLUBS,
	SPADES,
	NO_ROYAL,
	ONLY_ROYAL,
	REDS,
	BLACKS,
	ODDS,
	EVENS,
	HEARTLESS
}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	setFill()

func draw_cards(amount : int = 1) -> Array[DeckCard]:
	var drawn : Array[DeckCard] = []
	for i in range(amount):
		if cards.is_empty():
			reshuffle_discard_pile()
		var next_card = cards.pop_back()
		if next_card == null:
			print("No more cards to draw (Both deck and discard are empty)")
			return drawn
		if top_card == null:
			top_card = next_card
		print("Drew a card: ", next_card.get_card_name())
		drawn_cards.push_front(next_card)
		drawn.push_front(next_card)
	return drawn

func draw_top_card() -> DeckCard:
	draw_cards(1)
	return top_card

func play_top_card() -> DeckCard:
	if top_card == null:
		draw_top_card()
	return play_card_id(top_card.id)
	#if top_card == null:
		#draw_top_card()
	#var temp = top_card
	#discard_pile.append(top_card)
	#drawn_cards.erase(temp)
	#if drawn_cards.is_empty():
		#top_card = null
	#else:
		#top_card = drawn_cards.back()
	#print("Played a card: ", temp.get_card_name())
	#return temp

func discard_top_card() -> DeckCard:
	if top_card == null:
		draw_top_card()
	var temp = top_card
	discard_pile.append(top_card)
	drawn_cards.erase(temp)
	if drawn_cards.is_empty():
		top_card = null
		top_card = draw_top_card()
	else:
		top_card = drawn_cards.back()
	print("Discarded a card: ", temp.get_card_name())
	#top_card = draw_top_card()
	return temp

func discard_all_drawn() -> Array[DeckCard]:
	if top_card == null:
		draw_top_card()
	top_card = null
	var discarding = drawn_cards.duplicate()
	discard_pile.append_array(drawn_cards)
	drawn_cards = []
	top_card = draw_top_card()
	return discarding

func bottom_deck_all_drawn():
	var placing = drawn_cards.duplicate()
	placing.append_array(cards)
	cards = placing
	
	drawn_cards = []
	top_card = null
	top_card = draw_top_card()

func play_card_id(_id: int) -> DeckCard:
	var play_index = drawn_cards.find_custom(func(card :DeckCard):
		return card.id == _id
	)
	if play_index == -1:
		print("no card with that id in drawn")
		return null
	print("Playing card with id: ", _id)
	var temp = drawn_cards[play_index]
	if temp == top_card:
		drawn_cards.erase(top_card)
		if not drawn_cards.is_empty():
			top_card = drawn_cards.back()
		else:
			top_card = null
	else:
		drawn_cards.erase(temp)
	discard_pile.append(temp)
	
	if drawn_cards.is_empty():
		draw_top_card()
	
	return temp

func reshuffle_discard_pile():
	cards.append_array(discard_pile)
	discard_pile = []
	cards.shuffle()
	print("Reshuffled Deck...")
	print_all_cards()

func setFill():
	discard_pile = []
	cards = []
	
	match fill_type:
		FILL_TYPES.FULL52:
			print("Filling with all cards")
			cards = generateDeckFull52()
		FILL_TYPES.HEARTS:
			print("Filling with hearts")
			cards = generateDeckSuit([DeckCard.Suit.HEARTS])
		FILL_TYPES.DIAMONDS:
			print("Filling with diamonds")
			cards = generateDeckSuit([DeckCard.Suit.DIAMONDS])
		FILL_TYPES.CLUBS:
			print("Filling with clubs")
			cards = generateDeckSuit([DeckCard.Suit.CLUBS])
		FILL_TYPES.SPADES:
			print("Filling with spades")
			cards = generateDeckSuit([DeckCard.Suit.SPADES])
		FILL_TYPES.REDS:
			print("Filling with reds")
			cards = generateDeckSuit([DeckCard.Suit.HEARTS, DeckCard.Suit.DIAMONDS])
		FILL_TYPES.BLACKS:
			print("Filling with blacks")
			cards = generateDeckSuit([DeckCard.Suit.CLUBS, DeckCard.Suit.SPADES])
		FILL_TYPES.HEARTLESS:
			print("Filling with all but hearts")
			cards = generateDeckSuit([DeckCard.Suit.CLUBS, DeckCard.Suit.SPADES, DeckCard.Suit.DIAMONDS])
		FILL_TYPES.NO_ROYAL:
			print("Filling with only numbers")
			cards = generateDeckValueRange(1, 11)
		FILL_TYPES.ONLY_ROYAL:
			print("Filling with only royals")
			cards = generateDeckValueRange(11, 13)
		FILL_TYPES.EVENS:
			print("Filling with only evens")
			cards = generateDeckEven()
		FILL_TYPES.ODDS:
			print("Filling with only odds")
			cards = generateDeckOdd()
		_:
			print("Other fills not implemented yet")

func print_all_cards():
	for card in cards:
		print(card.get_card_name())

func generateDeckFull52() -> Array[DeckCard]:
	var deck : Array[DeckCard] = []
	for suit in [DeckCard.Suit.HEARTS, DeckCard.Suit.DIAMONDS, DeckCard.Suit.CLUBS, DeckCard.Suit.SPADES]:
		for value in range(DeckCard.minValue, DeckCard.maxValue + 1):
			deck.append(DeckCard.new(suit as DeckCard.Suit, value))
	return deck

## Generates a deck with card suits in the paramter array
func generateDeckSuit(suit: Array[DeckCard.Suit] = [DeckCard.Suit.HEARTS]) -> Array[DeckCard]:
	var deck : Array[DeckCard] = generateDeckFull52()
	return deck.filter(func(card): return card.suit in suit)

## Generates a deck with card values in the range [min, max)[br]
## [param min_val]:  inclusive[br]
## [param max_val]:  exclusive
func generateDeckValueRange(min_val: int, max_val: int) -> Array[DeckCard]:
	var deck : Array[DeckCard] = generateDeckFull52()
	return deck.filter(func(card): return card.value >= min_val and card.value < max_val)

## Generates a deck with only even valued cards (includes face cards)
func generateDeckEven() -> Array[DeckCard]:
	var deck : Array[DeckCard] = generateDeckFull52()
	return deck.filter(func(card): return card.value > 9 or card.value % 2 == 0)

## Generates a deck with only odd valued cards
func generateDeckOdd() -> Array[DeckCard]:
	var deck : Array[DeckCard] = generateDeckFull52()
	return deck.filter(func(card): return card.value % 2 == 1)

func shuffle():
	cards.shuffle()
