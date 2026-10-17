extends charms
class_name bassdeckcharms
const deck := preload("res://Card Stuff/CPU Deck/Scripts/deck_card.gd")
var decks:Array[deck]=[]
var change:int
var type:String


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func set_deck(_list:Array[deck]):
	var i:int
	i=0
	while (i<_list.size()):
		decks.push_back(_list[i])
		i+=1

func check_applical(card:deck)->bool:
	var found:bool
	found=false
	if(decks.has(card)):
		found=true
	return found

func appy_effce(_card:Array[deck]):
	if(super.avaible()):
		var i:int
		i=0
		while(i<_card.size()):
			if(check_applical(_card[i])):
				which_effect(_card[i])
			i+=1

func which_effect(_card:deck):
	if(type=="sub"):
		_card.decrease_value(change)
	else: if(type=="add"):
		_card.increase_value(change)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
