extends charms
class_name battlecharms
const deck := preload("res://Card Stuff/CPU Deck/Scripts/deck_card.gd")
const resstance:=preload("res://emay/resstance.gd")
const weakness:= preload("res://emay/weakness.gd") 
var buff : weakness=weakness.new()
var debuff: resstance=resstance.new()
var multiplyer:float
var didiver:float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func set_bot(_list1:Array[deck],_list2:Array[deck]):
	buff.set_weak(_list1)
	debuff.set_rest(_list2)

func check_buff(_card:deck)->bool:
	return buff.check_weak(_card)

func check_debuff(_card:deck)->bool:
	return debuff.check_rest(_card)

func appy_buff(num:int)->int:
	if(super.avaible()):
		return num * multiplyer
	else:
		return num

func appy_debuff(num:int)->int:
	if(super.avaible()):
		return num / didiver
	else:
		return num

func set_power(mulit:float,divd:float):
	multiplyer = mulit
	didiver = divd


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
