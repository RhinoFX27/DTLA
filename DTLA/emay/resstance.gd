class_name resstance
extends Node
const Deck := preload("res://Card Stuff/CPU Deck/Scripts/deck_card.gd")
var cards:Array[Deck]=[]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func set_rest(_list:Array[Deck]):
	var i:int
	i=0
	while(_list.size()>i):
		cards.push_back(_list[i])
		i=i+1

func check_rest(_list) ->bool:
	var i:int
	i=0
	var found : bool
	found = false
	while(cards.size()>i && found != true):
		if(cards[i] == _list):
			found = true
		i=i+1
	return found
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
