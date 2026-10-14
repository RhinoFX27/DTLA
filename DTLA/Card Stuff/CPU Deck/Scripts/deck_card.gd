class_name DeckCard
extends Resource

enum Suit {HEARTS, DIAMONDS, CLUBS, SPADES, MIXED}
const minValue = 1
const maxValue = 13

@export var suit : Suit = Suit.SPADES
## 1 for Ace, 11, 12, 13 for J, Q, K
@export var value : int = 1

var id: int= 0
static var next_id: int = 0

func _init(p_suit : Suit = Suit.SPADES, p_value : int = 1) -> void:
	id = next_id
	next_id += 1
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

func is_even() -> bool:
	if value > 10:
		return false
	return value % 2 == 0

func is_odd() -> bool:
	if value > 10:
		return false
	return value % 2 == 1

func is_royal() -> bool:
	return value > 10

func is_value(_value: int = 1) -> bool:
	return value == _value

func is_suit(_suit: DeckCard.Suit) -> bool:
	return suit == _suit

func is_less_than(_value: int) -> bool:
	return value < _value

func is_greater_than(_value: int) -> bool:
	return value > _value

func is_less_than_card(other: DeckCard) -> bool:
	return value < other.value

func is_greater_than_card(other: DeckCard) -> bool:
	return value > other.value

func is_equal_value_to_card(other: DeckCard) -> bool:
	return value == other.value

func is_same_suit_to_card(other: DeckCard) -> bool:
	return suit == other.suit

func identical_to(other: DeckCard) -> bool:
	return self.is_equal_value_to_card(other) and self.is_same_suit_to_card(other)
