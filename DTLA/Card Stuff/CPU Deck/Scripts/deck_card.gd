class_name DeckCard
extends Resource

enum Suit {HEARTS, DIAMONDS, CLUBS, SPADES, MIXED}
const minValue = 1
const maxValue = 13

@export var suit : Suit = Suit.SPADES
## 1 for Ace, 11, 12, 13 for J, Q, K
@export var value : int = 1

func _init(p_suit : Suit = Suit.SPADES, p_value : int = 1) -> void:
	suit = p_suit
	value = p_value

func increase_value(amount: int):
	value = max((value + amount) % 14, 1)

func decrease_value(amount: int):
	value = (value - amount)
	if value <= 0:
		value = max(13 - abs(value), 1)


func get_card_name() -> String:
	var value_str = card_value_to_name()
	var suit_str = card_suit_to_name()
	return value_str + " of " + suit_str

func card_value_to_name(_value: int = value) -> String:
	var value_str = str(value)
	match value:
		1: value_str = "Ace"
		11: value_str = "Jack"
		12: value_str = "Queen"
		13: value_str = "King"
	if value > 13:
		value_str = "Obscurity"
	return value_str

func card_suit_to_name(_suit: DeckCard.Suit = suit) -> String:
	var suit_str = ""
	match suit:
		Suit.HEARTS: suit_str = "Hearts"
		Suit.DIAMONDS: suit_str = "Diamonds"
		Suit.CLUBS: suit_str = "Clubs"
		Suit.SPADES: suit_str = "Spades"
		Suit.MIXED: suit_str = "Mixed"
		_: suit_str = "Oddities"
	return suit_str
