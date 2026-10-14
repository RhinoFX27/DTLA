class_name enamy
extends Node
const Deck := preload("res://Card Stuff/CPU Deck/Scripts/deck_card.gd")
var cards:Array[Deck]=[]
const resstance := preload("res://emay/resstance.gd")
const weakness := preload("res://emay/weakness.gd")
var weak: weakness=weakness.new()
var rest: resstance=resstance.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
