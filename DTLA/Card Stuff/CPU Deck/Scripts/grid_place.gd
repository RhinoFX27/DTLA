class_name GridPlace
extends Node2D

var connection_right : GridPlace = null
var connection_down : GridPlace = null

var card : DeckCard = null
var card_sprite : Sprite2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func clear():
	if card:
		card = null
	if card_sprite:
		card_sprite.queue_free()
		card_sprite = null

func slide_right(incoming_card: DeckCard):
	if card == null:
		card = incoming_card
		return
	if connection_right == null:
		card_sprite.queue_free()
		card = incoming_card
		return
	
	connection_right.slide_right(card)
	var tween := create_tween()
	tween.tween_property(card_sprite, "global_position", connection_right.global_position, 1.0)
	card_sprite.reparent(connection_right)
	connection_right.card_sprite = card_sprite
	card = incoming_card


func slide_down(incoming_card: DeckCard):
	if card == null:
		card = incoming_card
		return
	if connection_down == null:
		card_sprite.queue_free()
		card = incoming_card
		return
	
	connection_down.slide_down(card)
	var tween := create_tween()
	tween.tween_property(card_sprite, "global_position", connection_down.global_position, 1.0)
	card_sprite.reparent(connection_down)
	connection_down.card_sprite = card_sprite
	card = incoming_card
