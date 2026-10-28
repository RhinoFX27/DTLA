class_name charms
extends Node
var title:String 
var timer:int 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func set_timer(_newtime):
	timer=_newtime

func subtimer():
	timer-=1

func avaible()->bool:
	
	if(timer==0):
		return false
	else:
		return true

func set_new_name(new_title):
	title = new_title
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
