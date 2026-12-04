extends Sprite2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func process_damg():
	update_animation("hit")

func update_animation(input):
	$AnimationPlayer.play(input)

func damge(line_scored):
	var avgdp =10
	var damge
	var numcard
	var same_suit =true
	var same_num =true
	var suit
	var num
	for point in line_scored:
		var card_in_slot=point.card_in_slot_info
		if !point.card_in_slot:
			continue
		if(rest.has(card_in_slot.get_node("Rank").text) || rest.has(card_in_slot.card_suit)):
			damge += avgdp -1
		elif (weak.has(card_in_slot.get_node("Rank").text) || weak.has(card_in_slot.card_suit)):
			damge += avgdp +1
		else :
			damge += avgdp
		
		if(suit != card_in_slot.card_suit && numcard >0 ):
			same_suit= false
		if(num !=card_in_slot.get_node("Rank") && numcard >0 ):
			same_num =false
		num=card_in_slot.get_node("Rank")
		suit=card_in_slot.card_suit
		numcard +=1
	if(numcard<3): 
		damge = damge*2
	if(same_num):
		damge=damge*4
	if(same_suit):
		damge=damge*2
	if(vuible >0):
		damge+=3
		vuible -=1 
	hp -= damge
	process_damg()


func check_misjack(Line_score):
	var num
	for point in Line_score:
		if !point.card_in_slot:
			continue 
		num += point.get.node("Rank")
	if(num>21):
		if(weaked >0):
			sandamg+=1
			weaked-=1
		GlobalRunManager.player_current_sanity-=sandamg
	else:
		damge(Line_score)
