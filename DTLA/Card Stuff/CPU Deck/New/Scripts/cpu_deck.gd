extends Node2D

const CARD_SCENE_PATH = "res://Card Stuff/CPU Deck/New/Scenes/cpu_card.tscn"
const CARD_DRAW_SPEED = 0.2

var deck_database_reference = "res://Card Stuff/Player Deck/Scripts/CardDatabase.gd"
var cpu_deck = []
var cards_in_grid = []
var cpu_discard = []
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	deck_database_reference = preload("res://Card Stuff/Player Deck/Scripts/CardDatabase.gd")
	create_deck()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func create_deck():
	# Generate a deck from database then shuffle.
	var i = 0
	for suit in deck_database_reference.CPUCARDS["Suits"]:
		var sprite_path = str(deck_database_reference.CPUCARDS["Sprites"][i])
		for card in deck_database_reference.CPUCARDS["Cards"].size():
			cpu_deck.append([deck_database_reference.CPUCARDS["Cards"][card], suit, sprite_path, deck_database_reference.CPUCARDS["Values"][card]])
		i += 1
	cpu_deck.shuffle()

func draw_card():
	var card_drawn = cpu_deck[0]
	cards_in_grid.append(card_drawn)
	cpu_deck.erase(card_drawn)
	# If the last card was drawn, disable the deck.
	#if cpu_deck.size() == 0:
	var card_scene = preload(CARD_SCENE_PATH)
	var new_card = card_scene.instantiate()
	var card_image_path = card_drawn[2]
	new_card.get_node("Rank").text = card_drawn[0]
	new_card.get_node("CardImage").texture = load(card_image_path)
	new_card.card_suit = card_drawn[1]
	new_card.card_value = card_drawn[3]
	$"..".add_child(new_card)
	return new_card
