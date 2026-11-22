extends Node2D

const CARD_SCENE_PATH = "res://Card Stuff/Player Deck/Scenes/card.tscn"
const CARD_DRAW_SPEED = 0.2
const HAND_MAX = 10

var player_deck = ["Shelter From The Storm" ,"Gone Digging" ,"Heart Eyes", "In The Clubs", "Diamonds Are Forever", "Nap", "Yard Sale", "Moving Van", "Upper", "Downer", "Moving Van", "Upper", "Downer", "Forget"]
var card_database_reference
var player_discard = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$RichTextLabel.text = str(player_deck.size())
	card_database_reference = preload("res://Card Stuff/card_database.gd")
	player_deck.shuffle()

# Draws a card from the player deck.
func draw_card():
	# Prevents the player from drawing if they have no cards in their deck or in discard.
	if player_deck.size() == 0 and player_discard.size() == 0:
		return
	
	# Prevents the player from drawing if they are at max hand size.
	if $"../PlayerHand".player_hand.size() == HAND_MAX:
		return
	
	# Reshuffles deck.
	if player_deck.size() == 0:
		for card in player_discard:
			player_deck.append(card)
		player_discard.clear()
		player_deck.shuffle()
		$RichTextLabel.text = str(player_deck.size())
	
	# Instantiates card from database.
	var card_drawn = player_deck[0]
	player_deck.erase(card_drawn)
	$RichTextLabel.text = str(player_deck.size())
	var card_scene = preload(CARD_SCENE_PATH)
	var new_card = card_scene.instantiate()
	var card_image_path = str(card_database_reference.CARDS[card_drawn][2])
	var card_ability_script_path = str(card_database_reference.CARDS[card_drawn][3])
	if card_ability_script_path:
		new_card.ability_script = load(card_ability_script_path).new()
	new_card.get_node("Name").text = str(card_database_reference.CARDS[card_drawn][0])
	new_card.get_node("EffectToolTip").text = str(card_database_reference.CARDS[card_drawn][1])
	new_card.get_node("CardImage").texture = load(card_image_path)
	new_card.targets = card_database_reference.CARDS[card_drawn][4]
	$"../../CardManager".add_child(new_card)
	new_card.name = str(card_database_reference.CARDS[card_drawn][0])
	$"../PlayerHand".add_card_to_hand(new_card, CARD_DRAW_SPEED)
	new_card.get_node("AnimationPlayer").play("card_flip")
