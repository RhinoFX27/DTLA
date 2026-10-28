class_name enamy
extends Node
const Deck := preload("res://Card Stuff/CPU Deck/Scripts/cpu_deck.gd")

const resstance := preload("res://emay/resstance.gd")
const weakness := preload("res://emay/weakness.gd")
var weak: weakness=weakness.new()
var rest: resstance=resstance.new()
var health:int 
 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func set_both(cards1:Array[Deck],cards2:Array[Deck]):
	weak.set_weak(cards1)
	rest.set_rest(cards2)

func damge(_list:Array[Deck]):
	var i :int
	var avgdp:int
	var dp :int
	i=0
	avgdp=10
	dp=0
	while(i<_list.size()):
		if(weak.check_weak(_list[i])):
			dp = dp + (avgdp*2)
		#else:if(battle.check_buff(_list[i])):
		#	dp=dp+battle.appy_buff(dp)
		else :if(rest.check_rest(_list[i])):
			dp=dp+(avgdp/2) 
		#else:if(battle.check_debuff(_list[i])):
		#	dp=dp+battle.appy_debuff(dp)
		else:
			dp=dp+avgdp
		i=i+1
	if(_list.size()<3):
		dp=dp*2
		if(_list[0].card_suit_to_name()==_list[1].card_suit_to_name()):
			dp=dp*2
	else: 
		if(_list[0].card_suit_to_name()==_list[1].card_suit_to_name()&&_list[0].card_suit_to_name()==_list[2].card_suit_to_name()):
			dp=dp*2
			if(_list[0].card_value_to_name()==_list[1].card_value_to_name()&&_list[0].card_value_to_name()==_list[2].card_value_to_name()):
				dp=dp*4
	health = health-dp
	#if (line[0].card_suit == line[1].card_suit == line[2].card_suit)

func check_dead()->bool:
	if(health <= 0):
		return  true
	else: 
		return false
	
func lost_head(_list:Array[Deck])->int:
	var i :int
	var avgdp:int
	var dp :int
	i=0
	avgdp=10
	dp=0
	while(i<_list.size()):
		if(weak.check_weak(_list[i])):
			dp = dp + (avgdp/2)
		else :if(rest.check_rest(_list[i])):
			dp=dp+(avgdp*2) 
	return dp


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
